-- Terraform tokens use the active One Dark Pro groups, not a separate palette.
local M = {}

--- Treesitter and terraform-ls groups that should follow the theme.
local links = {
  ['@keyword'] = '@keyword',
  ['@keyword.conditional'] = '@keyword',
  ['@keyword.repeat'] = '@keyword',
  ['@keyword.operator'] = '@keyword',
  ['@keyword.directive'] = '@variable.builtin',
  ['@type'] = '@type',
  ['@type.builtin'] = '@type',
  ['@label'] = '@variable',
  ['@property'] = '@property',
  ['@variable'] = '@variable',
  ['@variable.member'] = '@variable.member',
  ['@variable.parameter'] = '@variable.parameter',
  ['@string'] = '@string',
  ['@string.special'] = '@string',
  ['@number'] = '@number',
  ['@boolean'] = '@boolean',
  ['@constant'] = '@constant',
  ['@constant.builtin'] = '@constant.builtin',
  ['@function'] = '@function',
  ['@function.call'] = '@function',
  ['@comment'] = '@comment',
  ['@operator'] = '@operator',
  ['@punctuation.bracket'] = '@punctuation.bracket',
  ['@punctuation.delimiter'] = '@punctuation.delimiter',
  ['@punctuation.special'] = '@punctuation.special',

  ['@lsp.type.hcl-blockType'] = '@keyword',
  ['@lsp.type.hcl-blockLabel'] = '@variable',
  ['@lsp.type.hcl-attrName'] = '@property',
  ['@lsp.type.hcl-string'] = '@string',
  ['@lsp.type.hcl-number'] = '@number',
  ['@lsp.type.hcl-bool'] = '@boolean',
  ['@lsp.type.hcl-keyword'] = '@keyword',
  ['@lsp.type.hcl-functionName'] = '@function',
  ['@lsp.type.hcl-typePrimitive'] = '@type',
  ['@lsp.type.hcl-typeComplex'] = '@type',
  ['@lsp.type.hcl-referenceStep'] = '@variable',
  ['@lsp.type.hcl-objectKey'] = '@property',
  ['@lsp.type.hcl-mapKey'] = '@property',
  ['@lsp.typemod.hcl-blockLabel.terraform-type'] = '@type',
  ['@lsp.typemod.hcl-blockLabel.terraform-name'] = '@variable',

  ['@lsp.type.type'] = '@type',
  ['@lsp.type.enumMember'] = '@variable',
  ['@lsp.type.property'] = '@property',
  ['@lsp.type.string'] = '@string',
  ['@lsp.type.number'] = '@number',
  ['@lsp.type.keyword'] = '@keyword',
  ['@lsp.type.function'] = '@function',
  ['@lsp.type.variable'] = '@variable',
  ['@lsp.type.parameter'] = '@variable.parameter',
}

function M.apply()
  for _, lang in ipairs({ 'terraform', 'terraform-vars' }) do
    for group, target in pairs(links) do
      vim.api.nvim_set_hl(0, group .. '.' .. lang, { link = target })
    end
  end
end

return M
