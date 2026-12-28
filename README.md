# Shraddha & Satyam wedding website

This folder contains the complete site code. `index.html` includes the layout, styles, wording, event timeline, animation, and JavaScript. The Home Bus wedding invite song is included as `wedding-invite-song.mp3`. The wedding film and its opening poster are included locally. The fonts load from public URLs, so visitors need an internet connection for those fonts.

Tap the invitation to play each film passage and stop at the next card. Cards that share a scene crossfade with a gentle camera move. After the final card, tap or scroll to the schedule and venue below. Nothing advances automatically. The music starts after a visitor gesture; if a browser blocks sound, a small message asks the visitor to tap anywhere. No playback buttons appear.

## Files

- `index.html` — website; edit the `DATA` block near the top of its script to change names, dates, events, or the venue.
- `haveli-4k.mp4` — 2160×3840 film used for the animated invitation. It is upscaled from the 720×1280 original; a matching native 4K source would provide more detail.
- `haveli-poster.jpg` — opening image shown while the film loads.
- `wedding-invite-song.mp3` — the wedding invite song supplied from Home Bus.
- `setup-ec2.sh` — run **on EC2** after cloning this repository from GitHub.
- `deploy-ec2.sh` — optional direct upload from your computer using an SSH key.
- `.gitignore` — keeps SSH keys out of Git.

## Preview on your computer

From this folder, run:

```bash
python3 -m http.server 8000
```

Open `http://localhost:8000` in your browser. Press Ctrl+C to stop the server.

## Push to GitHub

Create an empty GitHub repository, then run these commands **inside this folder**. Replace `YOUR_USERNAME` and `YOUR_REPOSITORY` with your repository details.

```bash
git init
git add .
git commit -m "Add wedding website"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
git push -u origin main
```

GitHub may ask you to sign in. Never commit your EC2 `.pem` key. If you prefer GitHub's website, upload the files in this folder to the **root** of the repository.

## Host from GitHub on EC2

1. Launch an Ubuntu or Amazon Linux 2023 EC2 instance. In its security group, allow inbound TCP **80** for website visitors and TCP **22** from your own IP address for SSH.
2. SSH into the instance as `ubuntu` (Ubuntu) or `ec2-user` (Amazon Linux):

   ```bash
   ssh -i /path/to/your-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
   ```

3. Install Git, clone your repository, and start Nginx:

   **Ubuntu**

   ```bash
   sudo apt-get update
   sudo apt-get install -y git
   git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git wedding-site
   cd wedding-site
   sudo bash setup-ec2.sh
   ```

   **Amazon Linux 2023**

   ```bash
   sudo dnf install -y git
   git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git wedding-site
   cd wedding-site
   sudo bash setup-ec2.sh
   ```

4. Open `http://YOUR_EC2_PUBLIC_IP/`. The script checks that Nginx serves the card. If the page does not load, check the instance's public IP and security group rule for port 80.

To publish a later GitHub update, run this on EC2 from the `wedding-site` folder:

```bash
git pull --ff-only
sudo bash setup-ec2.sh
```

For a permanent public address and HTTPS, point a domain at the EC2 instance (an Elastic IP keeps that address stable) and add a TLS certificate. The basic setup above serves the site over HTTP.

## Direct upload without GitHub

From this folder on your computer, run:

```bash
bash deploy-ec2.sh YOUR_EC2_PUBLIC_IP /path/to/your-key.pem ubuntu
```

For Amazon Linux 2023, replace `ubuntu` with `ec2-user`.

## Music

The included audio is copied unchanged from `/home/saurabhjain/wedding-invite-song.mp3.mpeg` on Home Bus. Its metadata identifies the track as “Love Story Background Music | Just Merried by Music Planet.” Confirm the usage terms for this recording before publishing the invitation publicly.
