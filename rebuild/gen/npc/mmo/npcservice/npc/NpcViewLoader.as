// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.npc
{
   import flash.display.DisplayObject;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.system.ApplicationDomain;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.npcservice.config.NpcConfigLoader;
   
   public class NpcViewLoader extends EventDispatcher
   {
      
      private static var _instance:NpcViewLoader;
      
      private static const NPC_VIEW_PATH_PREFIX:String = "npcview/npc";
      
      private static const NPC_VIEW_CLASS_PREFIX:String = "mmo.npc.Npc";
      
      private static const NPC_ICON_CLASS_PREFIX:String = "mmo.npc.NpcIcon";
      
      private static const DEFAULT_NPC_VIEW_PATH:String = "npcview/npc0";
      
      private static const DEFAULT_NPC_VIEW_CLASS_PREFIX:String = "mmo.npc.Npc0_";
      
      private static const DEFAULT_NPC_ICON_CLASS_PREFIX:String = "mmo.npc.NpcIcon0_";
      
      public function NpcViewLoader()
      {
         super();
      }
      
      public static function get instance() : NpcViewLoader
      {
         if(_instance == null)
         {
            _instance = new NpcViewLoader();
         }
         return _instance;
      }
      
      public function loadNpcView(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void
      {
         var str:String;
         var npcIdReal:int = 0;
         var className:String = null;
         var npcId:int = param1;
         var viewId:int = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         var thisObj:* = param5;
         npcIdReal = npcId;
         if(NpcConfigLoader.instance.npcRealIdMap[npcId] != null)
         {
            npcIdReal = int(NpcConfigLoader.instance.npcRealIdMap[npcId]);
         }
         str = NPC_VIEW_PATH_PREFIX + npcIdReal.toString();
         className = NPC_VIEW_CLASS_PREFIX + npcIdReal.toString() + "_" + viewId.toString();
         ResScheduler.getResource(str,function(param1:DisplayObject):void
         {
            var _loc2_:Class = domain.getDefinition(className) as Class;
            var _loc3_:DisplayObject = new _loc2_();
            callback.apply(thisObj,[npcId,_loc3_]);
         },className,function(param1:IOErrorEvent):*
         {
            onIOViewError(npcIdReal,viewId,domain,callback,thisObj);
         },null,ResPriority.HIGHEST,true,domain);
      }
      
      private function onIOViewError(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void
      {
         var className:String = null;
         var npcId:int = param1;
         var viewId:int = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         var thisObj:* = param5;
         var str:String = DEFAULT_NPC_VIEW_PATH;
         className = DEFAULT_NPC_VIEW_CLASS_PREFIX + viewId.toString();
         ResScheduler.getResource(str,function(param1:DisplayObject):void
         {
            var _loc2_:Class = domain.getDefinition(className) as Class;
            var _loc3_:DisplayObject = new _loc2_();
            callback.apply(thisObj,[npcId,_loc3_]);
         },className,null,null,ResPriority.NORMAL,true,domain);
      }
      
      public function loadNpcIcon(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void
      {
         var str:String;
         var npcIdReal:int = 0;
         var className:String = null;
         var npcId:int = param1;
         var iconId:int = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         var thisObj:* = param5;
         npcIdReal = npcId;
         if(NpcConfigLoader.instance.npcRealIdMap[npcId] != null)
         {
            npcIdReal = int(NpcConfigLoader.instance.npcRealIdMap[npcId]);
         }
         str = NPC_VIEW_PATH_PREFIX + npcIdReal.toString();
         className = NPC_ICON_CLASS_PREFIX + npcIdReal.toString() + "_" + iconId.toString();
         ResScheduler.getResource(str,function(param1:DisplayObject):void
         {
            // REVIVAL: a talk can name an expression its NPC's picture lacks (52 of the quest talks
            // of 2012–2014 do, in the live files too): the NPC's first expression is shown
            var cls:String = domain.hasDefinition(className) ? className : NPC_ICON_CLASS_PREFIX + npcIdReal.toString() + "_1";
            if(!domain.hasDefinition(cls))
            {
               return;
            }
            var _loc2_:Class = domain.getDefinition(cls) as Class;
            var _loc3_:DisplayObject = new _loc2_();
            callback.apply(thisObj,[npcId,_loc3_]);
         },"",function(param1:IOErrorEvent):*
         {
            onIOIconError(npcIdReal,iconId,domain,callback,thisObj);
         },null,ResPriority.NORMAL,true,domain);
      }
      
      private function onIOIconError(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void
      {
         var className:String = null;
         var npcId:int = param1;
         var iconId:int = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         var thisObj:* = param5;
         var str:String = DEFAULT_NPC_VIEW_PATH;
         className = DEFAULT_NPC_ICON_CLASS_PREFIX + iconId.toString();
         ResScheduler.getResource(str,function(param1:DisplayObject):void
         {
            // REVIVAL: the default figure (npcview/npc0) has expressions 1–5 only
            var cls:String = domain.hasDefinition(className) ? className : DEFAULT_NPC_ICON_CLASS_PREFIX + "1";
            var _loc2_:Class = domain.getDefinition(cls) as Class;
            var _loc3_:DisplayObject = new _loc2_();
            callback.apply(thisObj,[npcId,_loc3_]);
         },"",null,null,ResPriority.NORMAL,true,domain);
      }
   }
}

