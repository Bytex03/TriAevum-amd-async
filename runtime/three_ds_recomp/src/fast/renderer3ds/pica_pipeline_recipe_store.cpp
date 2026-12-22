#include "fast/renderer3ds/pica_pipeline_recipe_store.h"

#ifdef ENABLE_RENDERER3DS_VULKAN

#include <algorithm>
#include <cstring>
#include <fstream>
#include <system_error>
#include <type_traits>

namespace Fast::Renderer3ds {
namespace {

constexpr uint32_t kMagic = 0x52504154U; // "TAPR"
constexpr uint32_t kVersion = 1U;
constexpr uint32_t kSpirvMagic = 0x07230203U;
constexpr size_t kMaximumPrograms = 256U;
constexpr size_t kMaximumFileBytes = 64U << 20U;
constexpr size_t kMaximumVertexInputs = 32U;

template <typename T> void Put(std::vector<uint32_t>& words, const T& value) {
    static_assert(std::is_trivially_copyable_v<T> && sizeof(T) % sizeof(uint32_t) == 0U);
    const size_t at = words.size();
    words.resize(at + sizeof(T) / sizeof(uint32_t));
    std::memcpy(words.data() + at, &value, sizeof(T));
}

class Reader final {
  public:
    explicit Reader(std::span<const uint32_t> words) : mWords(words) {}
    template <typename T> T Get() {
        static_assert(std::is_trivially_copyable_v<T> && sizeof(T) % sizeof(uint32_t) == 0U);
        T value{};
        const auto words = Take(sizeof(T) / sizeof(uint32_t));
        if (!words.empty()) std::memcpy(&value, words.data(), sizeof(T));
        return value;
    }
    std::span<const uint32_t> Take(size_t count) {
        if (!mValid || count > mWords.size() - mAt) {
            mValid = false;
            return {};
        }
        const auto taken = mWords.subspan(mAt, count);
        mAt += count;
        return taken;
    }
    [[nodiscard]] bool Valid() const noexcept { return mValid; }
    [[nodiscard]] bool Finished() const noexcept { return mValid && mAt == mWords.size(); }

  private:
    std::span<const uint32_t> mWords;
    size_t mAt = 0;
    bool mValid = true;
};

uint64_t Checksum(std::span<const uint32_t> words) {
    uint64_t hash = 14695981039346656037ULL;
    for (const uint32_t word : words) hash = (hash ^ word) * 1099511628211ULL;
    return hash;
}

} // namespace

size_t PicaPipelineRecipeStore::Program(std::span<const uint32_t> spirv) {
    for (size_t index = 0; index < mPrograms.size(); ++index)
        if (std::ranges::equal(*mPrograms[index], spirv)) return index;
    if (mPrograms.size() >= kMaximumPrograms) return kNone;
    mPrograms.push_back(std::make_unique<Words>(spirv.begin(), spirv.end()));
    return mPrograms.size() - 1U;
}

size_t PicaPipelineRecipeStore::Observe(const NriPicaGraphicsPipelineDesc& desc) {
    if (desc.VertexSpirv.empty() || desc.FragmentSpirv.empty() || desc.VertexBindings.size() > kMaximumVertexInputs ||
        desc.VertexAttributes.size() > kMaximumVertexInputs || desc.ColorAttachmentCount > desc.Colors.size())
        return kNone;
    const size_t vertex = Program(desc.VertexSpirv);
    const size_t fragment = Program(desc.FragmentSpirv);
    if (vertex == kNone || fragment == kNone) return kNone;
    Words key;
    Put(key, static_cast<uint32_t>(vertex));
    Put(key, static_cast<uint32_t>(fragment));
    Put(key, desc.Topology);
    Put(key, desc.CullMode);
    Put(key, desc.FrontFace);
    Put(key, desc.Samples);
    Put(key, (desc.AlphaToCoverage ? 1U : 0U) | (desc.DepthTest ? 2U : 0U) | (desc.DepthWrite ? 4U : 0U) |
                 (desc.StencilTest ? 8U : 0U) | (desc.LogicOpEnabled ? 16U : 0U));
    Put(key, desc.DepthCompare);
    Put(key, desc.FrontStencil);
    Put(key, desc.BackStencil);
    Put(key, desc.LogicOp);
    Put(key, desc.DepthStencilFormat);
    Put(key, desc.ColorAttachmentCount);
    for (const auto& color : desc.Colors) Put(key, color);
    for (const auto format : desc.ColorFormats) Put(key, format);
    Put(key, static_cast<uint32_t>(desc.VertexBindings.size()));
    for (const auto& binding : desc.VertexBindings) Put(key, binding);
    Put(key, static_cast<uint32_t>(desc.VertexAttributes.size()));
    for (const auto& attribute : desc.VertexAttributes) Put(key, attribute);
    if (const auto found = mIndex.find(key); found != mIndex.end()) return found->second;
    const size_t index = Add(std::move(key));
    mChanged = mChanged || index != kNone;
    return index;
}

bool PicaPipelineRecipeStore::Decode(std::span<const uint32_t> words, size_t programs, Recipe& recipe,
                                     size_t& vertex, size_t& fragment) {
    Reader reader(words);
    vertex = reader.Get<uint32_t>();
    fragment = reader.Get<uint32_t>();
    auto& desc = recipe.Desc;
    desc.Topology = reader.Get<VkPrimitiveTopology>();
    desc.CullMode = reader.Get<VkCullModeFlags>();
    desc.FrontFace = reader.Get<VkFrontFace>();
    desc.Samples = reader.Get<VkSampleCountFlagBits>();
    const uint32_t flags = reader.Get<uint32_t>();
    desc.AlphaToCoverage = (flags & 1U) != 0U;
    desc.DepthTest = (flags & 2U) != 0U;
    desc.DepthWrite = (flags & 4U) != 0U;
    desc.StencilTest = (flags & 8U) != 0U;
    desc.LogicOpEnabled = (flags & 16U) != 0U;
    desc.DepthCompare = reader.Get<VkCompareOp>();
    desc.FrontStencil = reader.Get<VkStencilOpState>();
    desc.BackStencil = reader.Get<VkStencilOpState>();
    desc.LogicOp = reader.Get<VkLogicOp>();
    desc.DepthStencilFormat = reader.Get<VkFormat>();
    desc.ColorAttachmentCount = reader.Get<uint32_t>();
    for (auto& color : desc.Colors) color = reader.Get<VkPipelineColorBlendAttachmentState>();
    for (auto& format : desc.ColorFormats) format = reader.Get<VkFormat>();
    const uint32_t bindings = reader.Get<uint32_t>();
    if (!reader.Valid() || bindings > kMaximumVertexInputs) return false;
    for (uint32_t i = 0; i < bindings; ++i)
        recipe.Bindings.push_back(reader.Get<VkVertexInputBindingDescription>());
    const uint32_t attributes = reader.Get<uint32_t>();
    if (!reader.Valid() || attributes > kMaximumVertexInputs) return false;
    for (uint32_t i = 0; i < attributes; ++i)
        recipe.Attributes.push_back(reader.Get<VkVertexInputAttributeDescription>());
    return reader.Finished() && vertex < programs && fragment < programs &&
           desc.ColorAttachmentCount != 0U && desc.ColorAttachmentCount <= desc.Colors.size();
}

size_t PicaPipelineRecipeStore::Add(Words key) {
    if (mRecipes.size() >= kMaximumRecipes) return kNone;
    auto recipe = std::make_unique<Recipe>();
    size_t vertex = 0;
    size_t fragment = 0;
    if (!Decode(key, mPrograms.size(), *recipe, vertex, fragment)) return kNone;
    recipe->Desc.VertexSpirv = *mPrograms[vertex];
    recipe->Desc.FragmentSpirv = *mPrograms[fragment];
    recipe->Desc.VertexBindings = recipe->Bindings;
    recipe->Desc.VertexAttributes = recipe->Attributes;
    const size_t index = mRecipes.size();
    if (!mIndex.emplace(std::move(key), index).second) return kNone;
    mRecipes.push_back(std::move(recipe));
    return index;
}

bool PicaPipelineRecipeStore::Load(const std::filesystem::path& path, uint64_t stamp) {
    mPath = path;
    mStamp = stamp;
    mChanged = false;
    mIndex.clear();
    mRecipes.clear();
    mPrograms.clear();
    std::error_code error;
    const auto bytes = std::filesystem::file_size(path, error);
    if (error || bytes > kMaximumFileBytes || bytes % sizeof(uint32_t) != 0U || bytes < 8U * sizeof(uint32_t))
        return false;
    Words words(static_cast<size_t>(bytes) / sizeof(uint32_t));
    std::ifstream file(path, std::ios::binary);
    if (!file.read(reinterpret_cast<char*>(words.data()), static_cast<std::streamsize>(bytes))) return false;
    const auto body = std::span<const uint32_t>(words).first(words.size() - 2U);
    if (Reader(std::span<const uint32_t>(words).last(2U)).Get<uint64_t>() != Checksum(body)) return false;
    Reader reader(body);
    if (reader.Get<uint32_t>() != kMagic || reader.Get<uint32_t>() != kVersion || reader.Get<uint64_t>() != stamp)
        return false;
    const uint32_t programs = reader.Get<uint32_t>();
    bool valid = programs <= kMaximumPrograms;
    for (uint32_t i = 0; valid && i < programs; ++i) {
        const auto spirv = reader.Take(reader.Get<uint32_t>());
        valid = spirv.size() > 5U && spirv.front() == kSpirvMagic;
        if (valid) mPrograms.push_back(std::make_unique<Words>(spirv.begin(), spirv.end()));
    }
    const uint32_t recipes = valid ? reader.Get<uint32_t>() : 0U;
    valid = valid && recipes <= kMaximumRecipes;
    for (uint32_t i = 0; valid && i < recipes; ++i) {
        const auto key = reader.Take(reader.Get<uint32_t>());
        valid = reader.Valid() && Add(Words(key.begin(), key.end())) != kNone;
    }
    if (valid && reader.Finished()) return true;
    mIndex.clear();
    mRecipes.clear();
    mPrograms.clear();
    return false;
}

bool PicaPipelineRecipeStore::Save() {
    if (!mChanged || mPath.empty()) return false;
    Words words;
    Put(words, kMagic);
    Put(words, kVersion);
    Put(words, mStamp);
    Put(words, static_cast<uint32_t>(mPrograms.size()));
    for (const auto& program : mPrograms) {
        Put(words, static_cast<uint32_t>(program->size()));
        words.insert(words.end(), program->begin(), program->end());
    }
    // In the order they were added: the oldest are created first.
    std::vector<const Words*> keys(mRecipes.size());
    for (const auto& [key, index] : mIndex) keys[index] = &key;
    Put(words, static_cast<uint32_t>(keys.size()));
    for (const Words* key : keys) {
        Put(words, static_cast<uint32_t>(key->size()));
        words.insert(words.end(), key->begin(), key->end());
    }
    Put(words, Checksum(words));
    std::error_code error;
    std::filesystem::create_directories(mPath.parent_path(), error);
    auto temporary = mPath;
    temporary += ".tmp";
    {
        std::ofstream file(temporary, std::ios::binary | std::ios::trunc);
        file.write(reinterpret_cast<const char*>(words.data()),
                   static_cast<std::streamsize>(words.size() * sizeof(uint32_t)));
        if (!file.flush()) return false;
    }
    std::filesystem::rename(temporary, mPath, error);
    if (error) return false;
    mChanged = false;
    return true;
}

} // namespace Fast::Renderer3ds

#endif
