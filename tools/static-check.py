#!/usr/bin/env python3
"""Dependency-free static checks for Eclipse Arena."""
import argparse, re, sys
from pathlib import Path
FORBIDDEN=("jujutsu","gojo","sukuna","yuji","megumi","nobara","shenanigans")
PASSES=("2134604792","2134255878","2134273675")
def fail(message): raise ValueError(message)
def table_body(source, marker):
    start=source.find(marker)
    if start<0: fail("bloco não encontrado: "+marker)
    opening=source.find("{",start); depth=0; quote=None; escaped=False; comment=False
    for i in range(opening,len(source)):
        c=source[i]; n=source[i+1] if i+1<len(source) else ""
        if comment:
            if c=="\n": comment=False
            continue
        if quote:
            if escaped: escaped=False
            elif c=="\\": escaped=True
            elif c==quote: quote=None
            continue
        if c=="-" and n=="-": comment=True
        elif c in ("'",'"'): quote=c
        elif c=="{": depth+=1
        elif c=="}":
            depth-=1
            if depth==0: return source[opening+1:i]
    fail("tabela sem fechamento: "+marker)
def check(root):
    src=root/"src"; cp=src/"ReplicatedStorage/Shared/GameConfig.lua"
    sp=src/"StarterPlayer/StarterPlayerScripts/CharacterSelect.client.lua"; rp=root/"README.md"
    for p in (cp,sp,rp):
        if not p.is_file(): fail("arquivo ausente: "+str(p.relative_to(root)))
    config=cp.read_text(encoding="utf-8"); selection=sp.read_text(encoding="utf-8"); readme=rp.read_text(encoding="utf-8")
    chars=table_body(config,"Config.Characters")
    entries=list(re.finditer(r"^    ([A-Za-z][A-Za-z0-9_]*)\s*=\s*\{",chars,re.M)); ids=[m.group(1) for m in entries]
    if len(ids)!=24: fail("esperados 24 personagens; encontrados "+str(len(ids)))
    skill_total=special_total=ultimate_total=awakening_total=0
    for i,m in enumerate(entries):
        end=entries[i+1].start() if i+1<len(entries) else len(chars); block=chars[m.start():end]
        skills=table_body(block,"Skills"); count=len(re.findall(r"^\s*Name\s*=",skills,re.M))
        if count!=4: fail(ids[i]+": esperadas 4 skills; encontradas "+str(count))
        skill_total+=count
        for field in ("Special","Ultimate","Awakening"):
            n=len(re.findall(r"^\s*"+field+r"\s*=",block,re.M))
            if n!=1: fail(ids[i]+": campo "+field+" com contagem "+str(n))
        special_total+=len(re.findall(r"^\s*Special\s*=",block,re.M))
        ultimate_total+=len(re.findall(r"^\s*Ultimate\s*=",block,re.M))
        awakening_total+=len(re.findall(r"^\s*Awakening\s*=",block,re.M))
    if skill_total!=96: fail("esperadas 96 skills; encontradas "+str(skill_total))
    if (special_total,ultimate_total,awakening_total)!=(24,24,24): fail("contagens Special/Ultimate/Awakening inválidas")
    om=re.search(r"local order\s*=\s*\{([\s\S]*?)\}",selection)
    if not om: fail("lista order ausente em CharacterSelect")
    if re.findall(r'"([A-Za-z0-9_]+)"',om.group(1))!=ids: fail("ordem de CharacterSelect diferente das chaves de Config.Characters")
    files=[p for p in src.rglob("*") if p.is_file()]
    legacy=re.compile(r"(?<![\w.])(?:wait|spawn|delay)\s*\(")
    forbidden=re.compile(r"\b(?:"+"|".join(map(re.escape,FORBIDDEN))+r")\b",re.I)
    for p in files:
        content=p.read_text(encoding="utf-8",errors="replace")
        for pattern,label in ((legacy,"chamada legada"),(forbidden,"nome proibido")):
            hit=pattern.search(content)
            if hit:
                line=content.count("\n",0,hit.start())+1
                fail(label+" "+hit.group(0)+" em "+str(p.relative_to(root))+":"+str(line))
    for value in PASSES:
        if value not in config: fail("ID de gamepass ausente: "+value)
    if r"\n" in readme: fail("README contém sequência literal \\\\n")
    return ["PASS roster: 24 personagens","PASS skills: 96 (4 por personagem)","PASS Special: 24","PASS Ultimate: 24","PASS Awakening: 24","PASS CharacterSelect: ordem idêntica a Config.Characters","PASS Luau legado: nenhum wait()/spawn()/delay() em src/ ("+str(len(files))+" arquivos)","PASS nomes proibidos: nenhum em src/","PASS gamepasses: 2134604792, 2134255878, 2134273675","PASS README: sem sequência literal \\\\n"]
def main():
    parser=argparse.ArgumentParser(description=__doc__); parser.add_argument("--root",type=Path,default=Path(__file__).resolve().parents[1]); args=parser.parse_args()
    try:
        for line in check(args.root.resolve()): print(line)
    except (OSError,UnicodeError,ValueError) as error:
        print("FAIL: "+str(error),file=sys.stderr); return 1
    return 0
if __name__=="__main__": raise SystemExit(main())
