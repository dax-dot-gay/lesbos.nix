{
    config,
    lib,
    pkgs,
    inputs,
    ...
}:
{
    imports = [
        ./provision-secrets.nix
        ./chibisafe.nix
    ];
    lesbos = {
        info = {
            canonicalName = "srv-sharing";
            flake = "homelab";
            stateVersion = "26.05";
            runningVersion = "26.05";
        };
        proxmox = {
            enable = true;
            network.primary.bridge = "vmbr3";
            storage = {
                disk_size = "64G";
                virtiofs = [
                    {
                        name = "data";
                        mount = true;
                        id = "DATA";
                        expose_acl = true;
                        expose_xattr = true;
                    }
                ];
            };
            resources = {
                cores = 4;
                memory = 4096;
            };
            start = {
                on_boot = true;
                on_deploy = true;
                order = 100;
            };
        };
        base.users = {
            root = {
                enable = true;
                ssh.enable = true;
                password = {
                    enable = true;
                    hash = "$y$j9T$9SzE2hyeS5bCpdu9UkkRO/$Rs6.e4ZUsHfa8rIqCLsTpAhJ3ywcENaRGsenkPuO3x/";
                };
            };
            users = { };
        };
        volumes = {
            chibisafe-uploads = {
                enable = true;
                source = {
                    type = "share";
                    name = "data";
                    path = "/data/sharing/chibisafe";
                    ensureSource.enable = true;
                };
                destination = "/chibisafe/uploads";
                strategy.bindMapped = {
                    enable = true;
                    user = "chibisafe";
                    group = "chibisafe";
                    permissions = "0770";
                };
                required_by = [ "podman-chibisafe.service" ];
            };
        };
        backups = {
            chibisafe-database = {
                enable = true;
                settings = {
                    encryption = {
                        enable = true;
                        secret = "chibisafe/backup_key";
                    };
                    quota = "128G";
                };
                schedule = "hourly";
                sources.sqlite = {
                    enable = true;
                    type = "sqlite";
                    sqlite = {
                        path = "/chibisafe/database/local.db";
                        label = "Chibisafe Database";
                    };
                };
                repositories.data = {
                    enable = true;
                    type = "volume";
                    volume = {
                        type = "share";
                        name = "data";
                        path = "/systems/srv-sharing/chibisafe/database";
                    };
                };
            };
        };
    };

    users = {
        users.chibisafe = {
            isSystemUser = true;
            uid = 1000;
            group = "chibisafe";
        };
        groups.chibisafe = {
            uid = 1000;
        };
    };

    systemd.timers.podman-auto-update.wantedBy = [ "timers.target" ];
}
