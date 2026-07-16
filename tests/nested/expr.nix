{ lib }: lib.fromTree (lib.load { src = ./__fixture; }).tree
