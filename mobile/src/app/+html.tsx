import { ScrollViewStyleReset } from 'expo-router/html';
import type { ReactNode } from 'react';

const systemFontStack =
  '-apple-system, BlinkMacSystemFont, "SF Pro Text", "SF Pro Display", "SF Pro", "Segoe UI", system-ui, sans-serif';

export default function Root({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <head>
        <meta charSet="utf-8" />
        <meta httpEquiv="X-UA-Compatible" content="IE=edge" />
        <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no" />
        <title>Live Race Tracker (Belgrade)</title>
        <ScrollViewStyleReset />
        <style dangerouslySetInnerHTML={{ __html: responsiveBackground }} />
      </head>
      <body>{children}</body>
    </html>
  );
}

const responsiveBackground = `
html, body, #root {
  height: 100%;
  margin: 0;
  font-family: ${systemFontStack};
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}
body {
  background-color: #1a1d27;
  background-image: radial-gradient(rgba(255,255,255,0.07) 1px, transparent 1px);
  background-size: 18px 18px;
}
input, textarea, button, select {
  font-family: inherit;
}
#root {
  max-width: 430px;
  margin: 0 auto;
  overflow: hidden;
  box-shadow: 0 24px 80px rgba(0,0,0,0.45);
}
@media (orientation: landscape) {
  #root { max-width: 960px; }
}
`;
