-- P0516: execute the production trainer renderer using addon-owned geometry spies.
local rgba = {1,1,1,1}
local ns = {Theme={panelSurface={colors={title=rgba,body=rgba},motifs=setmetatable({}, {__index=function() return rgba end}),assets={panel='panel',divider='divider'}}}}
local function load(path) return assert(loadfile(path))('Logres', ns) end
load('Logres/Quest/TrainerPanelConfig.lua')
load('Logres/UI/NPCServiceEmptyState.lua')
local all, statusFrame
local function region(parent, kind)
    local f = {parent=parent, kind=kind}
    all[#all+1] = f
    function f:SetPoint(point, relative, relativePoint, x, y)
        if point=='TOPLEFT' and relativePoint=='TOPLEFT' then self.x=x;self.y=-y end
    end
    function f:SetSize(w,h) self.w=w;self.h=h end
    function f:SetText(s) self.text=s end
    function f:CreateTexture() return region(self,'texture') end
    function f:CreateFontString(_,_,font) local t=region(self,'text');t.font=font;return t end
    for _,method in ipairs({'SetTexture','SetVertexColor','SetTextColor','SetJustifyH','SetJustifyV','SetDrawLayer','EnableMouse','Hide','Show'}) do f[method]=function() end end
    return f
end
CreateFrame=function(_,_,parent) return region(parent,'frame') end
ns.NPCTrainerMotif={PaintFixtureRow=function() return true end}
ns.NPCTrainerComponents={Render=function(model)
    for _,entry in ipairs(model.elements) do if entry.id=='trainer.status' then statusFrame=entry.target end end
    return {styled=5}
end}
local landscape=load('Logres/Quest/TrainerLandscape.lua')
local g=ns.PanelConfigs.trainer.landscape.geometry
local names={'Tailoring 55/75 (Apprentice)','Enchanting 43/75 (Apprentice)','First Aid 1/75 (Apprentice)','Fishing 100/150 (Journeyman)','Cooking 99/150 (Journeyman)','Archaeology 1/75 (Apprentice)'}
local function find(owner,value)
    local hit
    for _,item in ipairs(all) do
        if item.parent==owner and item.text==value then assert(not hit, 'duplicate '..value);hit=item end
    end
    assert(hit,'missing text '..value);return hit
end
for _,empty in ipairs({false,true}) do
    for count=0,6 do
        all={};statusFrame=nil
        local owner=region(nil,'root')
        local view=empty and landscape.EmptyFixture() or landscape.Fixture()
        view.categories={'Trainer services'};view.activeCategory=1;view.localBrowse=true
        view.trainerFocus={title='Fishing trainer',rank='Journeyman 100/150',detail='No additional lessons shown'}
        view.professionContext=count>0 and {title='Your professions',lines={}} or nil
        if count>0 then for i=1,count do view.professionContext.lines[i]=names[i] end end
        local ok,reason,controls=landscape.Render(owner,view)
        assert(ok,reason)
        local footer=find(owner,view.profession)
        local expectedY=count>4 and 435 or 422
        assert(footer.y==expectedY-17 and footer.h==17)
        assert(controls.statusText==footer)
        assert(statusFrame and statusFrame.y==expectedY and statusFrame.y+statusFrame.h<=g.left.y+g.left.h)
        local previous=324
        for i=1,count do
            local t=find(owner,names[i]);assert(t.y>=previous,'overlapping profession rows')
            assert(t.y+t.h<=footer.y-2,'profession row overlaps status')
            assert(t.h>=15 and t.font=='GameFontHighlightSmall','profession font/height changed')
            if count<=4 then assert(t.y==326+(i-1)*19 and t.h==17,'normal geometry drift') end
            previous=t.y+t.h
        end
        assert(#controls.rows==#view.rows)
        assert(controls.detail.hover.w==460 and controls.detail.hover.h==63)
        assert(controls.detail.description.text==view.selected.description)
        assert(controls.trainText.text==view.trainLabel and controls.trainAllText.text==view.trainAll.label)
        assert(g.status.y==422 and g.left.h==352,'shared geometry mutated')
    end
end
print('P0516 actual renderer: 14 models, 0–6 professions, no status collision, baseline geometry retained')
