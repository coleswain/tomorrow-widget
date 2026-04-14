import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import svgr from 'vite-plugin-svgr';
import { devHostPlugin } from '@climacell/widgets-toolkit/plugins';

export default defineConfig({
  plugins: [
    react(),
    svgr({
      include: 'node_modules/@climacell/client-icons/**/*.svg',
    }),
    devHostPlugin(),
  ],
  css: {
    modules: {
      localsConvention: 'camelCase'
    }
  },
  build: {
    sourcemap: false,
    rollupOptions: {
      output: {
        entryFileNames: '[name].js',
        chunkFileNames: '[name].js',
        assetFileNames: '[name].[ext]'
      }
    }
  }
});
