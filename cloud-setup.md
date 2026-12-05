# Set up Google Cloud for Antigravity

This takes about 2 minutes. It creates a Google Cloud project, connects your event credits to it, and turns on the Agent Platform API, so Antigravity uses your credits instead of your personal Gmail quota.

## Run the setup

Run this in the terminal below (click the copy icon, paste it in the terminal and press Enter):

```sh
bash gcp-setup.sh
```

If Cloud Shell asks you to **Authorize**, click **Authorize**.

If the script says you haven't claimed your credits yet, open the claim link in a new tab ([claim credits](https://g.dev/credits/gdg-kolachi-road-to-devfest-buildathon-3); from 3 PM Pakistan time there's a second batch: [claim credits, batch 2](https://g.dev/credits/gdg-kolachi-road-devfest-buildathon-3-2)), click **Claim** and finish the phone verification, then press Enter in the terminal. Use the same Gmail account as here.

The [GCP credits redeeming guide](https://docs.google.com/document/u/0/d/1xCBpmkwQcLXkcUAbHoHj6OTt6h3mmhKCE5h2ruyQ5G4/mobilebasic) shows every step with screenshots.

## Copy your project ID

At the end you'll see a box with your **project ID**, like `agy-1202-k3x9p2`. Write it down or copy it.

## Sign in to Antigravity with it

In the Antigravity app:

1. Click **Use business account** (if you signed in before, choose **Other sign-in options** first).
2. Click **Continue with Google Cloud** and sign in with the **same Gmail account** you're using here.
3. Enter your project ID.
4. No Gemini Enterprise licence? Click **Use Agent Platform instead**, then **Next**.

That's it. The API is already on, so you won't hit the "API not enabled" error. Pick **Gemini 3.8 Flash** to make your credits last longest.

**Using the Antigravity CLI?** Run `agy`, choose **Use a Google Cloud project**, sign in with the same account, enter your project ID and continue with the **Agent Platform** plan.
