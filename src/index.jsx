import React from 'react';
import ReactDOM from 'react-dom/client';
import { StyledWrapper } from '@climacell/ui-core';
import sdk from '@climacell/widgets-sdk';
import { id } from './../widget.config.json';
import { App } from './components/app';
import 'normalize.css';
import '@climacell/client-styles/main.scss';

sdk.init({ id });

sdk.lifecycle.onInit(({ context, rootElement }) => {
  const element = document.querySelector(rootElement);
  context.root = ReactDOM.createRoot(element);
});

sdk.lifecycle.onRender(({ context, ...props }) => {
  context.root.render(
    <StyledWrapper>
      <App {...props} />
    </StyledWrapper>
  );
});

sdk.lifecycle.onDestroy(({ context }) => {
  context.root.unmount();
});

sdk.lifecycle.ready();
