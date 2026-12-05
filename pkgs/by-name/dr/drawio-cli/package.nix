{
  writeShellApplication,
  drawio,
  xvfb-run,
}:
# Headless draw.io: `drawio-cli -x -f png -o out.png in.drawio`
writeShellApplication {
  name = "drawio-cli";
  runtimeInputs = [
    drawio
    xvfb-run
  ];
  text = ''
    exec xvfb-run -a drawio --no-sandbox "$@"
  '';
}
