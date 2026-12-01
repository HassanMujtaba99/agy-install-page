# Set up Google Cloud for Antigravity

This takes about 2 minutes. It creates a Google Cloud project, connects your credits to it, and turns on the API that Gemini 4 Carbon and Argon need.

## Run the setup

Run this in the terminal below (click the copy icon, paste it in the terminal and press Enter):

```sh
bash gcp-setup.sh
```

If Cloud Shell asks you to **Authorize**, click **Authorize**.

If the script says you don't have a billing account yet, redeem the event credit code from the organisers in a new tab (or start the free trial), then press Enter in the terminal.

## Copy your project ID

At the end you'll see a box with your **project ID**, like `agy-1202-k3x9p2`. Write it down or copy it.

## Sign in to Antigravity with it

In the Antigravity app:

1. Choose **Use Business Account** (if you signed in before, choose **Other sign-in options** first).
2. Choose **Continue with Google Cloud** and sign in with the **same Google account** you're using here.
3. Billing model: **Pay As You Go**.
4. Project: paste your project ID.
5. Region: **Global**.

Now pick **Gemini 4 Carbon** or **Gemini 4 Argon** in the model menu. You're done.
