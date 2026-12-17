local millennium = require('millennium')
local utils = require('utils')
local fs = require('fs')
local json = require('json')

local epicCache,epicMtime
local function readEpic()
  local path=fs.join(millennium.steam_path(),'millennium','data','epic-games','cache','achievements.json')
  if not fs.is_file(path) then return nil end
  local mtime=fs.last_write_time(path)
  if epicCache and mtime and epicMtime==mtime then return epicCache end
  local text=utils.read_file(path)
  if type(text)~='string' or not text:match('^%s*{') then return nil end
  local ok,data=pcall(json.decode,text)
  if not ok or type(data)~='table' then return nil end
  epicCache,epicMtime=data,mtime
  return data
end

function EpicSummary()
  local data=readEpic(); if not data then return '{}' end
  local summary={}
  for name,row in pairs(data) do if type(row)=='table' and tonumber(row.total) then
    summary[tostring(row.app_name or name)]={total=tonumber(row.total)}
  end end
  return json.encode(summary)
end

function EpicAchievementSet(name)
  if type(name)~='string' or #name>128 or not name:match('^[%w_%-]+$') then return '{}' end
  local data=readEpic(); if not data then return '{}' end
  local row=data[name]
  if not row then for _,value in pairs(data) do if type(value)=='table' and value.app_name==name then row=value;break end end end
  if type(row)~='table' or (tonumber(row.total) or 0)<=0 or type(row.achievements)~='table' then return '{}' end
  return json.encode(row)
end

-- BEGIN FRONTEND
local frontend = [==========[
  let epicTimer, epicPromise, epicCache, epicViewed, epicViewedAt=0, epicBusy=false;
  let epicCacheAt=0, mappingAt=0, mappingCache=new Map();
  function epicMapping() {
    if (Date.now()-mappingAt<5000) return mappingCache;
    try { mappingCache=new Map(Object.entries(JSON.parse(localStorage.getItem('epic-games:app-ids:v1') || '{}')).map(([key, id]) => [Number(id) >>> 0, key])); mappingAt=Date.now(); return mappingCache; }
    catch { mappingAt=0; return new Map(); }
  }
  function epicAllowed(id, map, cache) {
    const plugin = window.PLUGIN_LIST?.['epic-games'], name = map.get(id);
    let isEpic = !!name;
    try { isEpic ||= plugin?.IsEpicApp?.(id) === true; } catch { return false; }
    if (!isEpic) return true;
    if (!name || !cache) return false;
    let data;
    try { const fn = plugin?.AchievementStore; data = (fn?.__cartridgesEpicOriginal ?? fn)?.call(plugin, 'GetMyAchievements', id)?.data; } catch { return false; }
    if (data && ['achieved','unachieved','hidden'].some(k => Object.keys(data[k] || {}).length)) return false;
    const item = cache[name] || Object.values(cache).find(x => x?.app_name === name);
    return !!item && item.total === 0;
  }
  function mayPublish(id,row,map,cache) {
    if(row?.source!=='epic')return epicAllowed(id,map,cache);
    const name=map.get(id), item=name && (cache?.[name] || Object.values(cache||{}).find(x=>x?.app_name===name));
    if(!name||window.PLUGIN_LIST?.['steam-cartridges']||window.SteamCartridges?.version)return false;
    // Epic's own achievement store contains the same data, not a competing native Steam schema.
    // Its presence must not prevent publishing the Epic row into Steam's achievement queries.
    if(row.cachedEpicName&&row.cachedEpicName!==name)return false;
    return item?Number(item.total)>0:row.cachedEpicName===name;
  }
  async function readEpicCache() {
    if (!window.PLUGIN_LIST?.['epic-games']&&!epicMapping().size) return undefined;
    if (epicCache && Date.now()-epicCacheAt<30000) return epicCache;
    if (!epicPromise) {
      const user=account;
      epicPromise = rpc('EpicSummary').then(data => {
        if(account===user&&data&&!data.error&&Object.keys(data).length){epicCache=data;epicCacheAt=Date.now();}
      }, () => {}).finally(() => { epicPromise = undefined; });
    }
    await Promise.race([epicPromise, new Promise(resolve => setTimeout(resolve,2000))]);
    return epicCache;
  }
]==========]
-- END FRONTEND

-- BEGIN FRONTEND
local frontend = [==========[
  function epicRow(id,name,data){
    const items=[],unlocks={};
    for(const a of Object.values(data?.achievements||{})){
      if(!a?.id||!a?.name)continue;
      items.push({id:String(a.id),name:a.name,description:a.description||'',icon:a.icon,icon_locked:a.icon_locked,hidden:!!a.hidden,global_pct:Number.isFinite(Number(a.rarity))?Number(a.rarity):undefined});
      if(a.unlocked)unlocks[String(a.id)]=activityTime(a.unlocked_at);
    }
    return items.length?{appid:String(id),source:'epic',achievements:items,unlocks,cachedEpicName:name}:undefined;
  }
  async function refreshViewedEpic(){
    if(stopped||epicBusy)return;
    clearTimeout(epicTimer);epicBusy=true;let attemptedId,attemptedAccount,changed=false;
    try{
      if(window.PLUGIN_LIST?.['steam-cartridges'] || window.SteamCartridges?.version)return;
      const user=prepareSelected(),id=viewedApp(),name=id&&epicMapping().get(id); if(!name)return;
      if(epicViewed===id && Date.now()-epicViewedAt<60000)return;attemptedId=id;attemptedAccount=user;
      const summary=await readEpicCache();
      if(stopped||account!==user)return;
      const item=summary?.[name]||Object.values(summary||{}).find(x=>x?.app_name===name);
      if(!item||Number(item.total)<=0)return;
      const data=await rpc('EpicAchievementSet',{name});
      if(stopped || account!==user || epicMapping().get(id)!==name || !data || typeof data!=='object')return;
      const row=epicRow(id,name,data);if(row){epicViewed=id;epicViewedAt=Date.now();persistRow(user,id,row,name);const old=rows.get(id);if(!sameRow(old,row)||old?.cachedEpicName!==name){rows.set(id,row);changed=true;clearTimeout(nativeTimer);updateNative();}}
      const epicRows=[...rows].filter(([,r])=>r.source==='epic');while(epicRows.length>10){const [old]=epicRows.shift();rows.delete(old);restoredRows.delete(old);schemaCache.delete(old);for(const [key,value] of pinned)if(value.id===old)pinned.delete(key);}
    }catch(e){console.warn('[PhalkLocalAchievements] Epic achievements',e);}
    finally{epicBusy=false;if(attemptedId&&!stopped&&account===attemptedAccount&&(changed||!activityAttempted.has(attemptedId))){activityAttempted.add(attemptedId);publishLibraryData();}if(!stopped)epicTimer=setTimeout(refreshViewedEpic,2000);}
  }
]==========]
-- END FRONTEND

return true
