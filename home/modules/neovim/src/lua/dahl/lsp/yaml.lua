vim.lsp.config("yamlls", {
	settings = {
		yaml = {
			schemas = {
				-- For other Kubernetes manifest names, use a schema modeline in the file.
				kubernetes = { "*.k8s.yml", "*.k8s.yaml" },
				["https://json.schemastore.org/kustomization.json"] = "kustomization.{yml,yaml}",
				["https://json.schemastore.org/chart.json"] = "Chart.{yml,yaml}",
				["https://gitlab.com/gitlab-org/gitlab/-/raw/master/app/assets/javascripts/editor/schema/ci.json"] =
					{ ".gitlab-ci.{yml,yaml}", ".gitlab/ci/**/*.{yml,yaml}" },
				["https://raw.githubusercontent.com/compose-spec/compose-spec/master/schema/compose-spec.json"] =
					{ "compose.{yml,yaml}", "compose.override.{yml,yaml}",
						"docker-compose.{yml,yaml}", "docker-compose.override.{yml,yaml}" },
				["https://raw.githubusercontent.com/argoproj/argo-workflows/master/api/jsonschema/schema.json"] =
					"*.argo-workflow.{yml,yaml}",
			},
		},
	},
})
vim.lsp.enable("yamlls")
