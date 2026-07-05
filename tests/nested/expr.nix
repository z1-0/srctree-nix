{ lib }: lib.toAttrs (lib.load { src = ./__fixture; }).tree
