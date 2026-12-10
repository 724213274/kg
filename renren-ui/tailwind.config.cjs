/** @type {import('tailwindcss').Config} */
module.exports = {
  // 只扫描 Vue/TS 源码，避免 iconfont.js 中的 SVG 路径被误识别为工具类
  content: ["./index.html", "./src/**/*.{vue,ts,jsx,tsx}"],
  corePlugins: {
    // 关闭 preflight，避免覆盖 Element Plus 的基础样式
    preflight: false
  },
  theme: {
    extend: {}
  },
  plugins: []
};
