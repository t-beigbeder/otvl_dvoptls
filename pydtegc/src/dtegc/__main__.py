import argparse
import base64
import os
import sys

from utils import aes


def _hdir(args):
    return os.path.join(args.root, args.host)


def _hkeyf(args):
    return os.path.join(args.root, args.host, "token.txt")


def _hkey(args):
    with open(_hkeyf(args), "r") as fi:
        for line in fi:
            return line


def init(args):
    os.mkdir(_hdir(args))
    tk = aes.new_token()
    with open(_hkeyf(args), "w") as fo:
        fo.write(f"{tk}\n")


def add_file(args):
    with open(args.path, "rb") as pfd:
        data = pfd.read()
        b64d = base64.b64encode(data)


def add_efile(args):
    pass


parser = argparse.ArgumentParser()
parser.add_argument("--host", required=True)
parser.add_argument("--cmd", required=True)
parser.add_argument("--root", required=True)
parser.add_argument("--key")
parser.add_argument("--value")
parser.add_argument("--evalue")
parser.add_argument("--path")
parser.add_argument("--epath")

args = parser.parse_args()
match args.cmd:
    case "init":
        # python -m dtegc --root /tmp --host poc-h --cmd init
        init(args)
    case "key":
        # python -m dtegc --root /tmp --host poc-h --cmd key
        sys.stdout.write(f"{_hkey(args)}\n")
    case "addfile":
        # python -m dtegc --root <dir> --host <host> --cmd add[e]file --path <localpath>
        if args.path is None:
            sys.stderr.write(f"path is required for {args.cmd}\n")
            exit(-1)
        add_file(args)
    case "addefile":
        if args.path is None:
            sys.stderr.write(f"path is required for {args.cmd}\n")
            exit(-1)
        add_efile(args)
