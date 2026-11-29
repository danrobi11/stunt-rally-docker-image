# stunt-rally-docker-image

Unofficial image of Stunt Rally 3.3. The game is GPL-3.0-or-later. This image downloads the official Linux archive at build time, on Fedora rawhide, with Fedora Mesa and ALSA.

The image is `ghcr.io/danrobi11/stunt-rally:latest`.

## How to

Create the config directory first. Podman does not create a missing bind source.

```
mkdir -p "$HOME/stuntrally-config"
```

```
podman pull ghcr.io/danrobi11/stunt-rally:latest

podman run -d --rm --name stuntrally \
  --security-opt label=disable \
  --userns=keep-id \
  --group-add keep-groups \
  -e DISPLAY="$DISPLAY" \
  -e SDL_VIDEODRIVER=x11 \
  -e SDL_AUDIODRIVER=alsa \
  -e HOME=/home/stuntrally \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v "$HOME/.asoundrc":/etc/asound.conf:ro \
  -v "$HOME/stuntrally-config":/home/stuntrally \
  -v /dev/input:/dev/input \
  -v /run/udev:/run/udev:ro \
  --device /dev/dri \
  --device /dev/snd \
  ghcr.io/danrobi11/stunt-rally:latest
```

`HOME` is that mount, so settings, logs, shaders, and ghosts stay on the host under `~/stuntrally-config` (`.config/stuntrally3`, `.cache/stuntrally3`, `.local/share/stuntrally3`). OpenAL uses the mounted `~/.asoundrc` through `/etc/asound.conf`. `/dev/input` and `/run/udev` are there so SDL can see a gamepad.

### X11

Add this to the end of `~/.bashrc` (or ~/.bash_profile):

```
# Allow local X11 access for containers
if [ -n "$DISPLAY" ]; then
  xhost +SI:localuser:$(id -un) >/dev/null 2>&1
fi
```

On a desktop environment, put `xhost-local.desktop` in `~/.config/autostart/`:

```
[Desktop Entry]
Type=Application
Name=Xhost Local
Exec=xhost +SI:localuser:%u
X-GNOME-Autostart-enabled=true
```

### Track editor

Same image, different entrypoint:

```
podman run -d --rm --name stuntrally-editor \
  --security-opt label=disable \
  --userns=keep-id \
  --group-add keep-groups \
  -e DISPLAY="$DISPLAY" \
  -e SDL_VIDEODRIVER=x11 \
  -e SDL_AUDIODRIVER=alsa \
  -e HOME=/home/stuntrally \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v "$HOME/.asoundrc":/etc/asound.conf:ro \
  -v "$HOME/stuntrally-config":/home/stuntrally \
  -v /dev/input:/dev/input \
  -v /run/udev:/run/udev:ro \
  --device /dev/dri \
  --device /dev/snd \
  --entrypoint ./sr-editor3.sh \
  ghcr.io/danrobi11/stunt-rally:latest
```
