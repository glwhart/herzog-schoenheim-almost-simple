import glob
def records(pattern, tag):
    out = []
    for f in glob.glob(pattern):
        txt = open(f).read().replace("\\\n", "")
        for line in txt.splitlines():
            if line.startswith(tag + "|"):
                out.append(line.split("|"))
    return out
