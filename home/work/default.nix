{
  pkgs,
  pkgs-unstable,
  pkgs-custom,
  ...
}:
{
  imports = [ ../common.nix ];

  home.packages = with pkgs; [
    kubectl
    kubectx
    kubernetes-helm
    k9s
    zoom-us
    pkgs-unstable.drawio
    hcloud
    terragrunt
    slack
    glab
    trivy
    crane
    pkgs-unstable.kind
    pkgs-unstable.doctl
    pkgs-unstable.k0sctl
    pkgs-unstable.openbao
    pkgs-custom.mgccli
    pkgs-custom.argocd-agentctl
    pkgs-custom.drawio-cli
    bicep
    pkgs-unstable.antigravity-cli
    (pkgs-unstable.google-cloud-sdk.withExtraComponents [
      pkgs-unstable.google-cloud-sdk.components.gke-gcloud-auth-plugin
    ])
  ];
}
