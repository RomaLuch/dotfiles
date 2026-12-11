local jdtls = require("jdtls")
local lsp_common = require("configs.lsp-common")

-- Например: /opt/homebrew/opt/jdtls/libexec
local jdtls_home = os.getenv("JDTLS_HOME")

if not jdtls_home or jdtls_home == "" then
  vim.notify("JDTLS_HOME не задан: Java LSP отключён", vim.log.levels.WARN)
  return
end

local launcher_jar = vim.fn.glob(jdtls_home .. "/plugins/org.eclipse.equinox.launcher_*.jar")
local config_dir = jdtls_home .. "/config_mac"

-- Корень проекта: Gradle / Maven / git
local root_markers = {
  "gradlew", "mvnw",
  "settings.gradle", "settings.gradle.kts",
  "build.gradle", "build.gradle.kts",
  "pom.xml",
  ".git",
}

-- Опциональный lombok: export LOMBOK_JAR=/path/to/lombok.jar
local lombok_jar = os.getenv("LOMBOK_JAR")
if lombok_jar and lombok_jar ~= "" and not vim.uv.fs_stat(vim.fn.expand(lombok_jar)) then
  vim.notify("LOMBOK_JAR указывает на несуществующий файл: " .. lombok_jar, vim.log.levels.WARN)
  lombok_jar = nil
end

local function build_cmd(root_dir)
  -- workspace зависит от корня проекта, а не от cwd
  local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. vim.fn.fnamemodify(root_dir, ":t")

  local cmd = {
    "java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=WARNING",
    "-Xms1g",
    "-Xmx2g",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
  }
  if lombok_jar and lombok_jar ~= "" then
    table.insert(cmd, "-javaagent:" .. lombok_jar)
  end
  vim.list_extend(cmd, {
    "-jar", launcher_jar,
    "-configuration", config_dir,
    "-data", workspace_dir,
  })
  return cmd
end

-- Google Java Format из конфига nvim
local format_xml = vim.fn.stdpath("config") .. "/java-google-format.xml"

local settings = {
  java = {
    signatureHelp = { enabled = true },
    contentProvider = { preferred = "fernflower" },
    saveActions = { organizeImports = true },
    completion = {
      favoriteStaticMembers = {
        "org.junit.jupiter.api.Assertions.*",
        "org.mockito.Mockito.*",
        "org.mockito.ArgumentMatchers.*",
        "java.util.Objects.requireNonNull",
        "java.util.Objects.requireNonNullElse",
      },
      importOrder = { "java", "javax", "com", "org" },
    },
    sources = {
      organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 },
    },
    configuration = { updateBuildConfiguration = "interactive" },
  },
}

if vim.uv.fs_stat(format_xml) then
  settings.java.format = {
    enabled = true,
    settings = { url = format_xml, profile = "GoogleStyle" },
  }
end

-- Автозапуск LSP для java
vim.api.nvim_create_autocmd("FileType", {
  pattern = "java",
  callback = function()
    local root_dir = vim.fs.root(0, root_markers) or vim.fn.getcwd()

    jdtls.start_or_attach({
      cmd = build_cmd(root_dir),
      root_dir = root_dir,
      settings = settings,
      capabilities = lsp_common.capabilities(),
      init_options = { extendedClientCapabilities = jdtls.extendedClientCapabilities },
      on_attach = function(client, bufnr)
        lsp_common.on_attach(client, bufnr)
        local function o(desc) return { buffer = bufnr, silent = true, desc = desc } end
        vim.keymap.set('n', '<Leader>jo', jdtls.organize_imports, o('Java: организовать импорты'))
        vim.keymap.set('n', '<Leader>jr', '<Cmd>JdtRestart<CR>', o('Java: перезапустить jdtls'))
        vim.keymap.set('n', '<Leader>jv', jdtls.extract_variable, o('Java: вынести в переменную'))
        vim.keymap.set('v', '<Leader>jm', function() jdtls.extract_method(true) end, o('Java: вынести в метод'))
      end,
    })
  end,
})
