# Run KochuKunj in the cloud with Instabox

**The illustrated version of this guide, with screenshots, is at https://kochukunj.com/guides/instabox/**

You don't need to know how to code. It takes about 15 minutes, and Instabox's free plan is enough. It needs a card, but doesn't charge it.

Before you start, you need a computer (Windows, macOS or Linux), a bank card for Instabox sign-up, and an API key from Anthropic, OpenAI or Google Gemini.

1. **Install Node.js.** Download the **LTS** version from https://nodejs.org, install it with the default choices, and restart your computer.
2. **Open a terminal.**
   - Windows: press Start, type `PowerShell`, and open it.
   - Mac: press Cmd + Space, type `Terminal`, and press Enter.
   - Linux: open the Terminal app.

   Then check Node.js is installed with `node --version`. Any version number is fine.
3. **Create your Instabox account.** Run `npx instabox@latest`, sign up in the page it opens (or enter the code it shows), then add a card at https://dashboard.instabox.sh/card. The card isn't charged.
4. **Create your cloud computer:**
   ```
   npx instabox@latest create --name kochukunj
   ```
5. **Install KochuKunj on it, with one command:**
   ```
   npx instabox@latest exec kochukunj -- sh -lc "curl -fsSL https://kochukunj.com/instabox.sh | sh"
   ```
   It ends with **"✅ KochuKunj is running on this Instabox machine."**
6. **Open KochuKunj.** Run this and leave the window open, then go to http://127.0.0.1:8787 in your browser:
   ```
   npx instabox@latest port-forward kochukunj 8787:8787
   ```
   Don't use `instabox port publish` for KochuKunj. KochuKunj has no password, so a public address would let anyone use your agents and keys.
7. **Add your AI key:** go to **Menu**, then **Providers and keys**, paste your key and click **Save**.
8. **Make your first agent:** click **New agent**, give it a name, pick your provider, click **Create**, and say hello.

## Use it from your phone

1. Install the [KochuKunj Android app](https://github.com/AbyvargheseMandapathel/kochukunj/releases/latest/download/kochukunj-android.apk).
2. In KochuKunj, go to **Menu**, then **Pair phone**. Type your email, click **Send code**, enter the 6-digit code from the email, and click **Sign in**.
3. Click **Show pairing code**, open the app on your phone, and point its camera at the QR code.

The phone and the cloud computer are connected end-to-end encrypted, through KochuKunj's servers at kochukunj.com.

## Day to day

| To do this | Do this |
|---|---|
| Open KochuKunj again | Run step 6, then open http://127.0.0.1:8787 |
| Wake the machine | On the free plan it pauses after 30 idle minutes, keeping everything. Run `npx instabox@latest start kochukunj` |
| Update KochuKunj | Run step 5 again. Your agents and chats are kept |
| Delete everything | `npx instabox@latest rm kochukunj`. This deletes all agents and chats, and can't be undone |
| See the logs | `npx instabox@latest exec kochukunj -- sh -lc "journalctl --user -u kochukunj -n 50"` |

The set-up script is [site/instabox.sh](../../site/instabox.sh). The website serves it at https://kochukunj.com/instabox.sh.
