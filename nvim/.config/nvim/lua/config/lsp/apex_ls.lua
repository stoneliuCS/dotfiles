-- apex-jorje-lsp.jar isn't published standalone - it only ships bundled
-- inside the salesforcedx-vscode-apex VS Code extension. install.sh pulls it
-- out of that extension's .vsix into ~/.local/share/apex-language-server.
return {
	cmd = function(dispatchers)
		local jar = vim.loop.os_homedir() .. "/.local/share/apex-language-server/apex-jorje-lsp.jar"
		-- nvim may not inherit JAVA_HOME (e.g. launched outside a login shell). Ask
		-- macOS for the JDK directly; plain "java" can resolve to the placeholder
		-- stub at /usr/local/bin/java, which exits without starting a JVM.
		local java_home = vim.env.JAVA_HOME
		if not java_home or java_home == "" then
			java_home = vim.fn.trim(vim.fn.system({ "/usr/libexec/java_home" }))
			if vim.v.shell_error ~= 0 then
				java_home = ""
			end
		end
		local cmd = {
			java_home ~= "" and (java_home .. "/bin/java") or "java",
			"-cp",
			jar,
			"-Ddebug.internal.errors=true",
			"-Ddebug.semantic.errors=false",
			"-Ddebug.completion.statistics=false",
			"-Dlwc.typegeneration.disabled=true",
			"apex.jorje.lsp.ApexLanguageServerLauncher",
		}
		return vim.lsp.rpc.start(cmd, dispatchers)
	end,
	filetypes = { "apex" },
	root_markers = { "sfdx-project.json" },
}
