import argparse
import os

from utils import aes


def _hdir(args):
    return os.path.join(args.root, args.host)


def _hkeyf(args):
    return os.path.join(args.root, args.host, "token.txt")


def init(args):
    # python -m dtegc --root /tmp --host poc-h --cmd init
    os.mkdir(_hdir(args))
    tk = aes.new_token()
    with open(_hkeyf(args), "w") as fo:
        fo.write(f"{tk}\n")


def add_file(args):
    # python -m dtegc --root /tmp --host poc-h --cmd init
    pass


def add_efile(args):
    pass


parser = argparse.ArgumentParser()
parser.add_argument("--host", required=True)
parser.add_argument("--cmd", required=True)
parser.add_argument("--root", required=True)

args = parser.parse_args()
match args.cmd:
    case "init":
        init(args)
    case "addfile":
        add_file(args)
    case "addefile":
        add_efile(args)
