import os
import sys
import argparse

from utils import aes


def _usage():
    sys.stderr.write(f"{sys.argv[0]} -d|-e\n")
    exit(-1)

def _getio(input, output):
    if not input or input == "-":
        inf = sys.stdin
    else:
        inf = open(input, "r")
    if not output or output == "-":
        outf = sys.stdout
    else:
        outf = open(output, "w")
    return inf, outf


def _encrypt(token, input, output):
    tk = aes.new_token()
    with open(token, "w") as tf:
        tf.write(f"{tk}")
    inf, outf = _getio(input, output)
    ind = inf.read()
    outf.write(aes.encrypt(ind, tk).decode("utf-8"))


def _decrypt(token, input, output):
    with open(token, "r") as tf:
        tk = tf.read()
    inf, outf = _getio(input, output)
    ind = inf.read()
    outf.write(aes.decrypt(ind, tk))


parser = argparse.ArgumentParser()
parser.add_argument("-e", "--encrypt", action='store_true')
parser.add_argument("-d", "--decrypt", action='store_true')
parser.add_argument("-t", "--token", required=True)
parser.add_argument("-i", "--input")
parser.add_argument("-o", "--output")

args = parser.parse_args()

if not args.encrypt and not args.decrypt:
    _usage()
if args.encrypt:
    _encrypt(args.token, args.input, args.output)
else:
    _decrypt(args.token, args.input, args.output)
