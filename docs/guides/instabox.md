# Run KochuKunj in the cloud with Instabox, and use it from your phone

**The full version of this guide is at https://kochukunj.com/guides/instabox/**

KochuKunj runs on a free Instabox cloud computer, without a window, and you use it from the KochuKunj Android app. You don't need to know how to code. It takes about 15 minutes, and the free plan is enough. Instabox needs a card, but doesn't charge it.

You need a computer for the set-up, an Android phone, a bank card for Instabox, and an API key from Anthropic, OpenAI or Google Gemini.

**On your computer:**

1. **Install Node.js:** download the **LTS** version from https://nodejs.org, install it, and restart your computer.
2. **Open a terminal:** PowerShell on Windows, or Terminal on Mac and Linux.
3. **Create your Instabox account:** run `npx instabox@latest`, then add a card at https://dashboard.instabox.sh/card.
4. **Create your cloud computer:** `npx instabox@latest create --name kochukunj`
5. **Install KochuKunj on it:**
   ```
   npx instabox@latest exec kochukunj -- sh -lc "curl -fsSL https://kochukunj.com/instabox.sh | sh"
   ```

**On your phone:**

6. **Install the [KochuKunj Android app](https://github.com/AbyvargheseMandapathel/kochukunj/releases/latest/download/kochukunj-android.apk)** and open it.

**On the cloud computer:**

7. **Connect:** `npx instabox@latest ssh kochukunj`
8. **Add your AI key:** `kochukunj key anthropic` (or `openai`, `gemini`, …), then paste the key when asked.
9. **Make an agent:** `kochukunj agent --name Helper`. Add `--provider openai` or `--provider gemini` if your key is for one of those.
10. **Pair your phone:**
    1. Run `kochukunj signin --email you@example.com` and type the 6-digit code from the email.
    2. Run `kochukunj pair` and point the phone app at the QR code.
    3. Leave the cloud computer with `exit`.

## Day to day

| To do this | Do this |
|---|---|
| Chat with your agents | Open the KochuKunj app on your phone |
| Wake the machine | On the free plan it pauses after 30 idle minutes, keeping everything. Run `npx instabox@latest start kochukunj` |
| Make more agents | Connect (step 7), then run `kochukunj agent --name NAME`. See them all with `kochukunj agents` |
| Update KochuKunj | Run step 5 again |
| Use it in a browser too | Run `npx instabox@latest port-forward kochukunj 8787:8787`, then open http://127.0.0.1:8787. Never use `port publish` |
| Delete everything | `npx instabox@latest rm kochukunj`. This deletes all agents and chats, and can't be undone |

The set-up script is [site/instabox.sh](../../site/instabox.sh). The website serves it at https://kochukunj.com/instabox.sh.
