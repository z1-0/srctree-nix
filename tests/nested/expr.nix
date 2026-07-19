{ lib }: lib.toAttrs (lib.loadHaumea { src = ./__fixture; }).tree
