# Deploy nanobot on Pergola

[Pergola](https://docs.pergola.cloud/docs/overview) is a deployment and runtime platform for web and server applications, a high-availability cluster with auto-scaling, failover handling, fully managed TLS certificates and much more.

[nanobot](https://github.com/HKUDS/nanobot) is an ultra-lightweight open-source personal AI agent. It runs a gateway with a bundled WebUI and connects to chat apps like Telegram, Discord, Slack or WhatsApp. It comes with memory, automations, MCP and skills, in a fraction of the code of comparable agents.

You can deploy your personal isolated nanobot instance on Pergola in a matter of minutes, just follow the steps below.

---
## Deployment Steps

If you do not have a Pergola account yet, signup here: https://console.pergola.cloud

You can use the [CLI](https://get.pergo.la/cli) as described below, or follow the same steps in the [web UI](https://console.pergola.cloud).

### 1. Create your Project

```sh
# Generate a unique project ID
PROJECT_ID="my-nanobot-$(openssl rand -hex 2)"

pergola create project $PROJECT_ID \
  --git-url https://github.com/datasophie/nanobot-pergola.git \
  --display-name "My nanobot"
```

---
### 2. Push Build
Push the build, it will run in the background:
```sh
pergola push build -p $PROJECT_ID
```
This may take a few minutes, but you can proceed with the next steps.

---
### 3. Create a Stage
This will be your personal nanobot environment:
```sh
pergola create stage dev -p $PROJECT_ID --type dev
```
You can create as many Stages as you wish.

---
### 4. Set environment variable `NANOBOT_WEB_TOKEN`
This password protects the WebUI, which is reachable via a public URL.
Generate a random secret and bind it to your Stage:
```sh
# Generate a random password
NANOBOT_WEB_TOKEN=$(openssl rand -hex 32)

# Bind the password to the stage
pergola add config-data default -p $PROJECT_ID -s dev \
  --env NANOBOT_WEB_TOKEN=$NANOBOT_WEB_TOKEN

# Show the password
echo "your NANOBOT_WEB_TOKEN: $NANOBOT_WEB_TOKEN"
# or retrieve it anytime from Pergola
pergola list config-data -p $PROJECT_ID -s dev default --with-values
```

---
### 5. Push Release once Build is ready
```sh
# Check if your build is ready
pergola list builds -p $PROJECT_ID

# Once ready, push a new release with the latest build and your configuration
pergola push release -p $PROJECT_ID -s dev -b main_b1 -c default

# Get URL of the just deployed nanobot WebUI
pergola list components -p $PROJECT_ID -s dev
```

👍 The part on Pergola is done. Now you can finish the setup of nanobot itself.

---
### 6. Connect your model provider
Open the URL Pergola has provided above and sign in with your `NANOBOT_WEB_TOKEN`. Then add your provider API key and choose a model in **Settings**, under **Models**.

🚀 **That's it! Your nanobot is live at the URL Pergola has provided above.**

---
## Operate

You can launch the nanobot CLI via:
```sh
pergola exec nanobot -p $PROJECT_ID -s dev -- runuser -u nanobot -- nanobot
```

or `bash` into your environment then run the commands you need:
```sh
pergola exec nanobot -p $PROJECT_ID -s dev -- runuser -u nanobot -- bash
```

For convenience, you can add this alias to your shell config:
```sh
alias nanobot="pergola exec nanobot -p $PROJECT_ID -s dev -- runuser -u nanobot -- nanobot"
```

Then run commands like `nanobot status` or `nanobot onboard --refresh`.
See [nanobot documentation](https://github.com/HKUDS/nanobot/blob/main/docs/cli-reference.md) for further CLI options and details.

`runuser -u nanobot` runs the command as the same unprivileged user as nanobot itself, so nanobot can still access the files the command creates.

**Any command you run is executed seamlessly *inside* the Stage, not on your local machine.**

---

### Configuration options

`/home/nanobot/.nanobot` is where nanobot stores its configuration `config.json`, sessions, memory, automations, media, logs and the agent workspace. The [pergola.yaml](pergola.yaml) maps this directory to a persistent storage, so data is not lost after a restart. nanobot creates `config.json` on the first start and owns it after that. Change it in the WebUI settings or with nanobot CLI commands.

You can manage the following configuration data on Pergola:

| Key | Description | Default |
|---|---|---|
| `NANOBOT_WEB_TOKEN` | Password of the WebUI | *(none)* must be set before first Release. Otherwise nanobot generates a random password and prints it to the logs |

nanobot only reads `NANOBOT_WEB_TOKEN` when it creates `config.json` on the first start. To change the password later, change `channels.websocket.tokenIssueSecret` in `config.json`. See [Pergola Stage Configuration](https://docs.pergola.cloud/docs/reference/configurations) for further details.

Run a single instance only, because nanobot stores sessions, memory and automations on the one persistent storage.

---
### Runtime dependencies

nanobot tools may shell out to system binaries. The container filesystem is ephemeral - every restart wipes manual installs or changes outside `/home/nanobot/.nanobot`. For persistent dependencies or further customisations, such as pinning another nanobot version, fork this repository, modify the [Dockerfile](Dockerfile) and point your [Pergola Project](https://docs.pergola.cloud/docs/reference/projects) to your new repository.

## Contributing

Pull requests are always welcome! Thank you.
