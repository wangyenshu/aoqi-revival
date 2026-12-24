// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 2014 configuration's NpcConfig has no npcRealIdMap (a later table of NPCs drawn by another NPC's picture): it is read only when there, else every NPC is drawn by its own picture.
package mmo.npcservice.config
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   
   public class NpcConfigLoader extends EventDispatcher
   {
      
      private static var _instance:NpcConfigLoader;
      
      private static const ConfigURL:String = "npc/npcconfig";
      
      public static const configLoaded:String = "configLoaddd";
      
      private var _npcMap:Object;
      
      private var _npcRealIdMap:Object;
      
      private var _sceneNpcMap:Object;
      
      private var _npcMenu:Object;
      
      private var _defaultTalk:Object;
      
      private var configDomain:ApplicationDomain;
      
      public function NpcConfigLoader(param1:ForceSigleton)
      {
         super();
      }
      
      public static function get instance() : NpcConfigLoader
      {
         if(_instance == null)
         {
            _instance = new NpcConfigLoader(new ForceSigleton());
         }
         return _instance;
      }
      
      public function init() : void
      {
         this.onGetConfig();
      }
      
      private function onGetConfig() : void
      {
         var _loc1_:Class = getDefinitionByName("mmo.config.NpcConfig") as Class;
         var _loc2_:Object = new _loc1_() as Object;
         this._npcMap = _loc2_.npcMap;
         this._npcRealIdMap = "npcRealIdMap" in _loc2_ ? _loc2_["npcRealIdMap"] : {};
         this._sceneNpcMap = _loc2_.sceneNpcMap;
         this._npcMenu = _loc2_.npcMenu;
         this._defaultTalk = _loc2_.defaultTalk;
         this.configDomain = null;
         this.dispatchEvent(new Event(configLoaded));
      }
      
      public function get npcMap() : Object
      {
         return this._npcMap;
      }
      
      public function get npcRealIdMap() : Object
      {
         return this._npcRealIdMap;
      }
      
      public function get sceneNpcMap() : Object
      {
         return this._sceneNpcMap;
      }
      
      public function get npcMenu() : Object
      {
         return this._npcMenu;
      }
      
      public function get defaultTalk() : Object
      {
         return this._defaultTalk;
      }
   }
}

class ForceSigleton
{
   
   public function ForceSigleton()
   {
      super();
   }
}
