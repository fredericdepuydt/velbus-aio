FROM homeassistant/home-assistant:2026.12.2
LABEL maintainer="Frederic Depuydt <frederic.depuydt@outlook.com>"
LABEL release-date="2026-12-11"
LABEL org.opencontainers.image.source="https://github.com/fredericdepuydt/velbus-aio"

# Home Assistant 2026.12.2 pins velbus-aio 2026.11.4. Its VMBELO
# thermostat settings request sends E7, but the panel requires E7 00.
# The backport also reports which settings replies were missing on timeout.
# https://github.com/cereal2nd/velbus-aio/issues/209
# Install the pinned fork revision during the build so the running container
# can use the patched library without downloading it. Remove this override
# once the Home Assistant image includes the upstream fix.
RUN uv pip install --system --no-deps --reinstall \
      'velbus-aio @ git+https://github.com/fredericdepuydt/velbus-aio.git@95a2c3f0c3f27b09258badb025c61616198b82cb' \
    && python -c 'from importlib.metadata import version; from velbusaio.messages.temp_sensor_settings_request import TempSensorSettingsRequest; assert version("velbus-aio") == "2026.11.4"; assert TempSensorSettingsRequest().data_to_binary().hex() == "e700"'
