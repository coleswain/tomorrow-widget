# Platform Widget Template

A starter template for building widgets on the Tomorrow.io Platform. It provides a basic structure and tools to help you get started quickly.

## Getting Started

### Installation

> **Note:** Even if it's not your first time, this step is important to ensure your environment is up to date.

1. Open the unzipped folder in Cursor (**File → Open Folder…**)
2. Open the terminal window (<kbd>⌘</kbd> + <kbd>J</kbd>)
3. Execute the following commands:
   ```shell
   chmod +x scripts/setup.sh
   ./scripts/setup.sh
   ```
4. Follow the on-screen prompts. You might be asked to enter your password multiple times. The password is your personal computer's password.
   - The password will not be visible as you type it.
   - If you never installed development tools on your computer, you might need to approve this prompt:

   <img src="docs/img/x-code.png" alt="Xcode prompt" width="600" />

5. If you get failures during `npm install`, run:
   ```shell
   npm run preinstall
   ```

### Testing Your Setup

Before beginning development, verify the environment setup and your access to the relevant resources:

1. Open the terminal window (<kbd>⌘</kbd> + <kbd>J</kbd>)
2. Run the following command:
   ```shell
   npm run test-access
   ```
3. Follow the instructions.
4. If any errors appear, make sure the installation step was successful. If the error persists, reach out to the Growth/Experts team or [#widget-builders-community](https://tomorrow-io.slack.com/archives/C0909PPLUHH) slack channel for assistance.

### Configure Cursor

Make sure `mcp-widgets-dev` is enabled and all tools are turned on:

![MCP configuration](docs/img/mcp.png)

## Development Tips

1. Change the model from the default **Auto** to **Opus 4.5** (or newer):

   <img src="docs/img/model.png" alt="Model selection" width="600" />

2. Set Auto-Run Mode to **Run Everything**:

   <img src="docs/img/auto-run.png" alt="Auto-run setting" width="600" />

3. Break down the work into small steps, and start a new chat/agent for each task. This improves agent performance and reduces context drift.
4. Use [chrome-devtools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp) which lets your coding agent control and inspect a live Chrome browser.


## Development Instructions

### Initial Setup of the Widget

Begin creating your widget using the Chat window:

1. Start a fresh chat (after the initial setup), and type:
   ```
   init
   ```
2. Follow the agent's instructions — assign a name, description, and other metadata and settings for the widget.

### Building the Widget

1. Once you conclude the init process, start building your widget by describing what you want:
   ```
   Create an app that [shows current weather conditions in major cities]
   ```
2. Browse our branded core UI components: [Storybook](https://ui-core.tomorrow.io/)

### Running the Widget Locally

1. Run the widget locally by asking the agent to start the app/widget, or by running:
   ```shell
   npm start
   ```
2. **You will be redirected to acquire an access token through the platform sign-in.** Once login is completed, the browser will close automatically and the local environment will appear:

![Local environment](docs/img/local.png)

In the local environment you can:

- View the widget by clicking **Render Widget**
- Customize the widget inputs
- Create input presets ("quick scenarios") and save them

> **Tip:** The agent can integrate and communicate with the local environment and iterate on it.

### Deploying the Widget

To deploy and preview your widget on the platform:

1. Ask the agent to `deploy`.
2. Once deployment succeeds, you will receive a direct link to view the widget on the **Builder's Sandbox**. You can also [navigate to it directly](https://app.tomorrow.io/sandbox).
3. The Sandbox provides a space where you can:
   - View and manage widgets
   - Test widgets in platform and dashboard context
   - Publish and un-publish widgets (requires elevated permission)

![Sandbox](docs/img/sandbox.png)

## Appendix

### Supported APIs

The following APIs are already set up and ready to use without additional configuration:

- [Tomorrow.io API](https://docs.tomorrow.io/reference) — Public and internal endpoints are available
- [Mapbox API](https://docs.mapbox.com/)
- [Google Maps API](https://developers.google.com/maps/documentation/javascript)

### Limitations

#### No Backend Support

Currently, the widget cannot:

- Share state across different users
- Perform offline or background processing
