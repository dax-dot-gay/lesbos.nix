{ config, pkgs, ... }:
{
    lesbos.secrets.system = {
        "chibisafe/env/JWT_SECRET" = { };
        "chibisafe/env/INSTANCE_ADMIN_USERNAME" = { };
        "chibisafe/env/INSTANCE_ADMIN_PASSWORD" = { };
    };

    sops.templates."chibisafe.env" = {
        owner = "chibisafe";
        group = "chibisafe";
        mode = "0440";
        content = ''
            JWT_SECRET=${config.sops.placeholder."chibisafe/env/JWT_SECRET"}
            INSTANCE_ADMIN_USERNAME=${config.sops.placeholder."chibisafe/env/INSTANCE_ADMIN_USERNAME"}
            INSTANCE_ADMIN_PASSWORD=${config.sops.placeholder."chibisafe/env/INSTANCE_ADMIN_PASSWORD"}
        '';
    };

    systemd.tmpfiles.rules = [
        "d /chibisafe/database 0770 chibisafe chibisafe -"
    ];

    environment.systemPackages = [ pkgs.sqlite ];

    virtualisation.podman = {
        enable = true;
        autoPrune.enable = true;
        dockerCompat = true;
    };

    virtualisation.oci-containers.backend = "podman";
    virtualisation.oci-containers.containers.chibisafe = {
        image = "ghcr.io/chibisafe/chibisafe:latest";
        environmentFiles = [
            config.sops.templates."chibisafe.env".path
        ];
        environment = {
            PUBLIC_ORIGIN = "https://share.dax.gay";
            FRONTEND_TRUST_PROXY_HOPS = "1";
        };
        volumes = [
            "/chibisafe/database:/app/database"
            "/chibisafe/uploads:/app/uploads"
        ];
        ports = [ "0.0.0.0:24424:24424" ];
        user = "1000:1000";
        serviceName = "podman-chibisafe";
    };

    networking.firewall.allowedTCPPorts = [ 24424 ];
}
