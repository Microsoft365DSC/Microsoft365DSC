import { createRoot } from 'react-dom/client';
import { App } from './App';
import { mergeStyles, registerIcons } from '@fluentui/react';
import { initializeIcons } from '@uifabric/icons';
import { FluentProvider, webLightTheme } from '@fluentui/react-components';

initializeIcons(undefined, { disableWarnings: true });
registerIcons({
  icons: {
    MicrosoftPlaces: <img src="/img/MicrosoftPlaces.png" alt="" style={{ height: '1em', width: '1em' }} />,
  },
});

// Inject some global styles
mergeStyles({
  ':global(body,html,#root)': {
    margin: 0,
    padding: 0,
    height: '100vh',
  },
});

const root = createRoot(document.getElementById('root')!);
root.render(
  <FluentProvider theme={webLightTheme}>
    <App />
  </FluentProvider>
);
