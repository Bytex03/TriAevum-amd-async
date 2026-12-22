#include "fast/renderer3ds/pica_pipeline_recipe_store.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iterator>

using namespace Fast::Renderer3ds;

namespace {
void Check(bool condition, const char* what) {
    if (condition) return;
    std::fprintf(stderr, "FAILED: %s\n", what);
    std::exit(1);
}

std::vector<char> ReadAll(const std::filesystem::path& path) {
    std::ifstream file(path, std::ios::binary);
    return {std::istreambuf_iterator<char>(file), std::istreambuf_iterator<char>()};
}

void WriteAll(const std::filesystem::path& path, const std::vector<char>& bytes) {
    std::ofstream file(path, std::ios::binary | std::ios::trunc);
    file.write(bytes.data(), static_cast<std::streamsize>(bytes.size()));
}
} // namespace

int main() {
    const auto directory = std::filesystem::temp_directory_path() / "pica_pipeline_recipe_store_tests";
    std::filesystem::remove_all(directory);
    const auto path = directory / "recipes.bin";
    const std::vector<uint32_t> vertex{0x07230203U, 1, 2, 3, 4, 5, 6};
    const std::vector<uint32_t> fragment{0x07230203U, 9, 8, 7, 6, 5, 4, 3};
    const std::vector<VkVertexInputBindingDescription> bindings{{0, 32, VK_VERTEX_INPUT_RATE_VERTEX}};
    const std::vector<VkVertexInputAttributeDescription> attributes{
        {0, 0, VK_FORMAT_R32G32B32A32_SFLOAT, 0}, {1, 0, VK_FORMAT_R32G32_SFLOAT, 16}};
    NriPicaGraphicsPipelineDesc desc;
    desc.VertexSpirv = vertex;
    desc.FragmentSpirv = fragment;
    desc.VertexBindings = bindings;
    desc.VertexAttributes = attributes;
    desc.CullMode = VK_CULL_MODE_BACK_BIT;
    desc.DepthTest = true;
    desc.DepthCompare = VK_COMPARE_OP_GREATER_OR_EQUAL;
    desc.StencilTest = true;
    desc.FrontStencil.reference = 77;
    desc.ColorAttachmentCount = 2;
    desc.Colors[1].colorWriteMask = 5;
    desc.ColorFormats[0] = VK_FORMAT_R16G16B16A16_SFLOAT;
    desc.DepthStencilFormat = VK_FORMAT_D32_SFLOAT_S8_UINT;

    PicaPipelineRecipeStore store;
    Check(!store.Load(path, 42), "a missing file loads nothing");
    Check(store.Observe(desc) == 0 && store.Observe(desc) == 0 && store.Size() == 1, "deduplicated");
    auto other = desc;
    other.DepthWrite = !other.DepthWrite;
    Check(store.Observe(other) == 1 && store.Size() == 2, "another state is another recipe");
    auto invalid = desc;
    invalid.FragmentSpirv = {};
    Check(store.Observe(invalid) == PicaPipelineRecipeStore::kNone, "incomplete description rejected");
    Check(store.Changed() && store.Save() && !store.Changed() && !store.Save(), "saved once");

    PicaPipelineRecipeStore loaded;
    Check(loaded.Load(path, 42) && loaded.Size() == 2 && !loaded.Changed(), "loaded");
    const auto& back = loaded.At(0).Desc;
    Check(std::ranges::equal(back.VertexSpirv, vertex) && std::ranges::equal(back.FragmentSpirv, fragment), "programs");
    Check(back.VertexBindings.size() == 1 && back.VertexBindings[0].stride == 32 &&
              back.VertexAttributes.size() == 2 && back.VertexAttributes[1].offset == 16, "vertex input");
    Check(back.CullMode == VK_CULL_MODE_BACK_BIT && back.DepthTest && back.StencilTest &&
              back.DepthCompare == VK_COMPARE_OP_GREATER_OR_EQUAL && back.FrontStencil.reference == 77 &&
              back.ColorAttachmentCount == 2 && back.Colors[1].colorWriteMask == 5 &&
              back.ColorFormats[0] == VK_FORMAT_R16G16B16A16_SFLOAT &&
              back.DepthStencilFormat == VK_FORMAT_D32_SFLOAT_S8_UINT, "state");
    Check(loaded.Observe(desc) == 0 && loaded.Observe(other) == 1 && !loaded.Changed(), "known after loading");

    PicaPipelineRecipeStore rejected;
    Check(!rejected.Load(path, 43) && rejected.Size() == 0, "another program family rejected");
    const auto good = ReadAll(path);
    for (size_t at = 0; at < good.size(); at += 3) {
        auto damaged = good;
        damaged[at] = static_cast<char>(damaged[at] ^ 0x41);
        WriteAll(path, damaged);
        Check(!rejected.Load(path, 42) && rejected.Size() == 0, "damaged file rejected");
    }
    for (size_t size = 0; size < good.size(); size += 5) {
        WriteAll(path, {good.begin(), good.begin() + static_cast<std::ptrdiff_t>(size)});
        Check(!rejected.Load(path, 42) && rejected.Size() == 0, "truncated file rejected");
    }
    Check(rejected.Observe(desc) == 0 && rejected.Save() && loaded.Load(path, 42) && loaded.Size() == 1,
          "a rejected file is replaced");
    std::filesystem::remove_all(directory);
    std::puts("ok");
}
