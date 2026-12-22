#pragma once

#ifdef ENABLE_RENDERER3DS_VULKAN

#include "fast/renderer3ds/nri_pica_pipeline_bridge.h"

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <map>
#include <memory>
#include <span>
#include <vector>

namespace Fast::Renderer3ds {

// The always-available pipelines a title's draws asked for, kept across
// sessions. A driver without pipeline libraries needs a whole pipeline per
// render state, slow to create, but the states barely change between areas:
// creating the known ones ahead of play covers areas never visited.
//
// Render thread only. Load() rejects a file of another program family
// (stamp), a damaged one and one out of bounds: the store then starts empty.
class PicaPipelineRecipeStore final {
  public:
    struct Recipe {
        std::vector<VkVertexInputBindingDescription> Bindings;
        std::vector<VkVertexInputAttributeDescription> Attributes;
        // Spans view the store's programs and the two vectors above.
        NriPicaGraphicsPipelineDesc Desc;
        bool Submitted = false;
        // Pipelines that adopt the recipe's once it is submitted.
        std::vector<NriPicaPipelineId> Waiting;
    };

    static constexpr size_t kMaximumRecipes = 1024U;
    static constexpr size_t kNone = SIZE_MAX;

    bool Load(const std::filesystem::path& path, uint64_t stamp);
    // Writes the file when recipes were added since the last Load/Save.
    bool Save();
    // The recipe of a description, added if new; kNone when full or invalid.
    size_t Observe(const NriPicaGraphicsPipelineDesc& desc);

    [[nodiscard]] size_t Size() const noexcept { return mRecipes.size(); }
    [[nodiscard]] Recipe& At(size_t index) { return *mRecipes.at(index); }
    [[nodiscard]] bool Changed() const noexcept { return mChanged; }

  private:
    using Words = std::vector<uint32_t>;
    size_t Program(std::span<const uint32_t> spirv);
    size_t Add(Words key);
    [[nodiscard]] static bool Decode(std::span<const uint32_t> words, size_t programs, Recipe& recipe,
                                     size_t& vertex, size_t& fragment);

    std::filesystem::path mPath;
    uint64_t mStamp = 0;
    bool mChanged = false;
    // Stable addresses: descriptions view them.
    std::vector<std::unique_ptr<Words>> mPrograms;
    std::vector<std::unique_ptr<Recipe>> mRecipes;
    std::map<Words, size_t> mIndex;
};

} // namespace Fast::Renderer3ds

#endif
