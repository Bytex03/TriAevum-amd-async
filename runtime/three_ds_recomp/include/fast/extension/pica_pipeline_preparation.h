#pragma once
#include "fast/extension/pica_pipeline_manifest.h"
#include "fast/extension/pica_nri_pipeline_state.h"
#include "fast/renderer3ds/pica_shader_source_identity.h"
#include "fast/renderer3ds/pica_vertex_artifact.h"

namespace Fast::Extension {
struct PicaPipelinePreparationItem {
    Renderer3ds::NriPicaGraphicsPipelineDesc Descriptor;
    std::vector<VkVertexInputBindingDescription> Bindings;
    std::vector<VkVertexInputAttributeDescription> Attributes;
    PicaPipelinePreparationItem() = default;
    PicaPipelinePreparationItem(const PicaPipelinePreparationItem&) = delete;
    PicaPipelinePreparationItem& operator=(const PicaPipelinePreparationItem&) = delete;
    PicaPipelinePreparationItem(PicaPipelinePreparationItem&&) = default;
    PicaPipelinePreparationItem& operator=(PicaPipelinePreparationItem&&) = default;
};
// A specialized fragment program's built-in SPIR-V, consulted before the
// pack (FindPicaBuiltInFragmentSpirv in a host that embeds the families).
using PicaBuiltInFragmentLookup = std::span<const uint32_t> (*)(
    const Renderer3ds::PicaShaderSourceIdentity& source, bool separateSamplers);
// The title's built-in vertex programs are consulted before the pack too, as the
// renderer does for every draw: the two binaries of one source may differ.
// Shader spans borrow the pack and the built-in families, which must outlive
// the item.
PicaPipelinePreparationItem ResolvePicaPipelinePreparationItem(
    const PicaGraphicsPipelineManifestEntry& entry,
    const PicaAotShaderPack& pack, VkFormat depthFormat,
    PicaBuiltInFragmentLookup builtIn = nullptr,
    std::span<const Renderer3ds::PicaVertexArtifact> vertices = {});
} // namespace Fast::Extension
