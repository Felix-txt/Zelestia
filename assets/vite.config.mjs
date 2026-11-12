import { defineConfig } from 'vite'
import vue from "@vitejs/plugin-vue";
import liveVuePlugin from "live_vue/vitePlugin";
import vuetify from "vite-plugin-vuetify" 

export default defineConfig({
  server: {
    port: 5173,
    strictPort: true,
    cors: true,
    host: '0.0.0.0',
    allowedHosts: true
  },
  optimizeDeps: {
    // https://vitejs.dev/guide/dep-pre-bundling#monorepos-and-linked-dependencies
    include: ["live_vue", "phoenix", "phoenix_html", "phoenix_live_view"],
  },
  ssr: {
      noExternal: process.env.NODE_ENV === "production" ? true : ["vuetify"],
      resolve: { conditions: ["import", "module", "browser", "default"] },
    },
    build: {
    manifest: false,
    ssrManifest: false,
    rollupOptions: {
      input: ["js/app.js"],
    },
    outDir: "../priv/static",
    emptyOutDir: true,
  },
  // LV Colocated JS and Hooks
  // https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.ColocatedJS.html#module-internals
  resolve: {
    alias: {
      "@": ".",
      "phoenix-colocated": `${process.env.MIX_BUILD_PATH}/phoenix-colocated`,
    },
  },
  plugins: [
    vue(),
    vuetify({ autoImport: true }),
    liveVuePlugin()
  ]
});
