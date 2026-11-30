#!/usr/bin/env python3
"""P0520: bounded item readiness and late acceptance preserve safe ownership."""
from pathlib import Path
import shutil, subprocess
r = Path(__file__).resolve().parents[1]
d = (r/'Logres/Quest/Dialogue.lua').read_text()
recover = d.split('function Dialogue:RecoverIncompleteProgress(',1)[1].split('function Dialogue:HandleQuestProgress()',1)[0]
for token in ('eventItemID ~= ticket.itemID','success ~= true','self.presentationGeneration ~= ticket.generation','combat ~= false','progress.questID ~= ticket.questID','progress.title ~= ticket.title','progress.body ~= ticket.body','ticket.attempts >= 3','self:ActivateIncompleteProgress(progress.title, body)','self:HidePresentation("progress-stock-owned")'):
    assert token in recover, token
assert 'C_Timer' not in recover and 'OnUpdate' not in recover
assert recover.index('self:ReadIncompleteProgress(progress)') < recover.index('self:PresentText(') < recover.index('self:ActivateIncompleteProgress(')
accepted=d.split('if event == "QUEST_ACCEPTED" then',1)[1].split('if event == "QUEST_TURNED_IN" then',1)[0]
assert accepted.index('self:ShouldPreserveNewGossipOnAccepted(accepted)') < accepted.index('self:ClearActiveDetail(')
gossip=d.split('function Dialogue:ShouldPreserveNewGossipOnAccepted(',1)[1].split('function Dialogue:ShouldPreserveNewOfferOnAccepted(',1)[0]
for token in ('accepted ~= self.pendingAcceptedOfferQuestID','self.optionSession.liveReadOnly ~= true','self.optionSession.questGreeting == true','NPCGossipStockParking.IsParked()','audit.active == true','parking.pending == false'):
    assert token in gossip, token
assert 'self.pendingIncompleteProgress = nil' in d.split('function Dialogue:HidePresentation(reason)',1)[1].split('function Dialogue:Goodbye()',1)[0]
assert 'self:RecoverIncompleteProgress(event, select(1, ...), select(2, ...))' in d
assert 'self:RecoverIncompleteProgress(event)' in d
assert 'P0520_NPC_STAGE_AND_ITEM_READINESS.md' in (r/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(r/'tools/test_p0520_npc_readiness.lua')],cwd=r,check=True)
print('P0520 readiness and gossip ownership STATIC PASS; Forever UNVERIFIED')
