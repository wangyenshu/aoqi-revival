// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.handler
{
   import flash.display.Sprite;
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.npc.NpcGenerateInfo;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.npcservice.barrage.TaskBarrageManager;
   import mmo.npcservice.config.NpcConfigLoader;
   import mmo.npcservice.data.TalkContextInfo;
   import mmo.npcservice.util.TalkUtil;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class TalkPanelShowPre
   {
      
      private static var _instance:TalkPanelShowPre;
      
      private var talkPanel:Sprite;
      
      private var currentXml:XML;
      
      private var showTalkDelay:Function;
      
      public function TalkPanelShowPre(param1:ForceSingleton)
      {
         super();
      }
      
      public static function get instance() : TalkPanelShowPre
      {
         if(_instance == null)
         {
            _instance = new TalkPanelShowPre(new ForceSingleton());
         }
         return _instance;
      }
      
      public function showDefaultTalkPanel(param1:int) : void
      {
         var _loc4_:XML = null;
         var _loc2_:XML = TalkUtil.getDefultTalk(param1);
         if(_loc2_ == null)
         {
            if(TalkPanelDisplayer.isShown == true)
            {
               TalkPanelDisplayer.removeDialog();
            }
            new TalkPanelDisplayer(this.talkPanel,new TalkContextInfo(XML("<context str=\"小奥奇，你好啊！\" />"),1,this.conbineMenu(param1)),param1).show(false,true);
            return;
         }
         var _loc3_:XMLList = _loc2_.context;
         if(_loc3_.length() > 1)
         {
            throw new Error("配置错了，大于1！");
         }
         for each(_loc4_ in _loc3_)
         {
            this.showXml(_loc4_,param1);
         }
      }
      
      private function showXml(param1:XML, param2:int) : void
      {
         if(TalkPanelDisplayer.isShown == true)
         {
            TalkPanelDisplayer.removeDialog();
         }
         new TalkPanelDisplayer(this.talkPanel,new TalkContextInfo(param1,1,this.conbineMenu(param2)),param2).show(false,true);
      }
      
      public function showTalk(param1:XML, param2:int, param3:int = 1, param4:Boolean = false, param5:int = 0, param6:Boolean = false) : void
      {
         var xmllist:XMLList = null;
         var myXml:XML = null;
         var xml:XML = param1;
         var npcId:int = param2;
         var iconId:int = param3;
         var viewBtnOk:Boolean = param4;
         var nameIndex:int = param5;
         var canSkip:Boolean = param6;
         xmllist = xml.dialog.context;
         if(xmllist.length() > 1)
         {
            throw new Error("配置错了，不等于1！" + xmllist.length());
         }
         this.showTalkDelay = function():void
         {
            var _loc1_:XML = null;
            for each(_loc1_ in xmllist)
            {
               myXml = _loc1_;
            }
            if(TalkPanelDisplayer.isShown == true)
            {
               TaskBarrageManager.instance.storeCurBarrage(TalkPanelDisplayer.getPanel());
               TalkPanelDisplayer.removeDialog();
            }
            new TalkPanelDisplayer(talkPanel,new TalkContextInfo(myXml,iconId),npcId,nameIndex,canSkip).show(true,viewBtnOk);
         };
         EnterFrameManager.instance.registerNextFrame(function():void
         {
            if(SceneManager.getInstance().isLoading)
            {
               SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,onSceneInited);
            }
            else
            {
               showTalkDelay.apply();
            }
         });
      }
      
      private function onSceneInited(param1:SceneManagerEvent) : void
      {
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
         if(this.showTalkDelay != null)
         {
            this.showTalkDelay.apply();
            this.showTalkDelay = null;
         }
      }
      
      private function conbineMenu(param1:int) : XMLList
      {
         var _loc10_:String = null;
         var _loc11_:String = null;
         var _loc2_:Object = NpcConfigLoader.instance.npcMenu;
         var _loc3_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         var _loc4_:String = param1.toString() + "_" + _loc3_;
         var _loc5_:XMLList = _loc2_[_loc4_];
         var _loc6_:String = "";
         var _loc7_:Object = NpcManager.instance.getNpcAddedMenu(param1);
         var _loc8_:HashMap = NpcConfigLoader.instance.sceneNpcMap[_loc3_];
         var _loc9_:NpcGenerateInfo = _loc8_.getValue(param1);
         if(_loc7_ != null)
         {
            for(_loc10_ in _loc7_)
            {
               _loc6_ = _loc6_ + "<choice type=\"" + _loc7_[_loc10_].type + "\" str=\"" + _loc10_ + "\" action=\"" + _loc7_[_loc10_].action + "\"></choice>";
            }
         }
         if(_loc6_ == "" && _loc5_ != null)
         {
            return _loc5_;
         }
         if(_loc6_ != "" && _loc5_ == null)
         {
            return XMLList("<dialog>" + _loc6_ + "</dialog>");
         }
         if(_loc6_ != "" && _loc5_ != null)
         {
            _loc11_ = _loc5_.toXMLString();
            _loc11_ = _loc11_.replace("</dialog>","");
            return XMLList(_loc11_ + _loc6_ + "</dialog>");
         }
         return null;
      }
   }
}

class ForceSingleton
{
   
   public function ForceSingleton()
   {
      super();
   }
}
