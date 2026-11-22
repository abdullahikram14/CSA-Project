"""Rebuild test images with a RV32-capable GCC/objcopy toolchain on PATH."""
from pathlib import Path
import argparse, subprocess, tempfile
def build(directory, prefix):
    src=Path(__file__).resolve().parent
    with tempfile.TemporaryDirectory() as scratch:
        elf=Path(scratch)/"kernels.elf";flat=elf.with_suffix(".bin")
        subprocess.run([prefix+"gcc","-Os","-march=rv32imc","-mabi=ilp32","-ffreestanding",
            "-fno-pic","-mno-relax","-msmall-data-limit=0","-nostdlib","-DUSE_XDOTP4",
            "-T",src/"kernels.ld",src/"start.S",src/"selftest.c",src/"int8_kernels.c","-o",elf],check=True)
        subprocess.run([prefix+"objcopy","-O","binary",elf,flat],check=True)
        data=flat.read_bytes()
        (directory/"kernels.mem").write_text("".join(f"{b:08b}\n" for b in data))
        data=data.ljust(4096,b"\x00")
        (directory/"kernel_data.mem").write_text("".join(f"{int.from_bytes(data[i:i+4],'little'):032b}\n" for i in range(0,4096,4)))
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("--prefix",default="riscv-none-elf-")
    args=p.parse_args();dst=Path(__file__).resolve().parents[1]/"MEMFILES";dst.mkdir(exist_ok=True);build(dst,args.prefix)
