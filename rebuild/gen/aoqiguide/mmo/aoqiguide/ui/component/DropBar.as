// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui.component
{
   import fl.containers.ScrollPane;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.utils.getDefinitionByName;
   import mmo.aoqiguide.AoqiGuideData;
   import mmo.common.McDigitHelper;
   import mmo.common.utils.panel.helper.ClickHelper;
   
   public class DropBar extends EventDispatcher
   {
      
      public static const ON_TITLE_CHANGE:String = "ON_TITLE_CHANGE";
      
      public static const TASK_COUNT:int = 10;
      
      private var dropBar:Sprite;
      
      private var dropList:Sprite;
      
      private var finishSpList:Array = [];
      
      private const FINISH_SP_PREFIX:String = "finish_";
      
      private const JUMP_SP_PREFIX:String = "btnJumpPage_";
      
      private var clickHelper:ClickHelper;
      
      private var fightPower:MovieClip;
      
      private var currentPage:int;
      
      private var isShowing:Boolean;
      
      private var mcBack:Sprite;
      
      private var scrollPane:ScrollPane;
      
      public function DropBar(param1:Sprite)
      {
         super();
         this.dropBar = param1;
         this.initComponent();
         this.initListener();
      }
      
      private function initComponent() : void
      {
         var _loc2_:Class = null;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         this.mcBack = this.dropBar.getChildByName("mcBack") as Sprite;
         this.mcBack.visible = false;
         this.dropList = this.dropBar["droplist"];
         if(this.dropList == null)
         {
            _loc2_ = getDefinitionByName("mmo.aoqiguide.DropList_res") as Class;
            _loc3_ = new _loc2_();
            this.dropList = _loc3_.getChildByName("droplist") as Sprite;
         }
         var _loc1_:int = 0;
         while(_loc1_ < TASK_COUNT)
         {
            _loc4_ = this.dropList.getChildByName(this.FINISH_SP_PREFIX + _loc1_) as Sprite;
            this.finishSpList.push(_loc4_);
            _loc4_.visible = false;
            _loc5_ = this.dropList.getChildByName(this.JUMP_SP_PREFIX + _loc1_) as Sprite;
            _loc5_.mouseChildren = false;
            _loc5_.buttonMode = true;
            _loc1_++;
         }
         this.fightPower = this.dropBar.getChildByName("fightpower") as MovieClip;
         this.currentPage = AoqiGuideData.instance.getCurrentDefineId();
         this.updateFightPower();
         this.scrollPane = new ScrollPane();
         this.scrollPane.move(5,65);
         this.scrollPane.setSize(210,315);
         this.dropBar.addChild(this.scrollPane);
         this.scrollPane.visible = false;
         this.scrollPane.setStyle("downArrowDownSkin",Tp_ScrollArrowDown_downSkin);
         this.scrollPane.setStyle("downArrowOverSkin",Tp_ScrollArrowDown_overSkin);
         this.scrollPane.setStyle("downArrowUpSkin",Tp_ScrollArrowDown_upSkin);
         this.scrollPane.setStyle("downArrowDisabledSkin",Tp_ScrollArrowDown_upSkin);
         this.scrollPane.setStyle("upArrowDownSkin",Tp_ScrollArrowUp_downSkin);
         this.scrollPane.setStyle("upArrowOverSkin",Tp_ScrollArrowUp_overSkin);
         this.scrollPane.setStyle("upArrowUpSkin",Tp_ScrollArrowUp_upSkin);
         this.scrollPane.setStyle("upArrowDisabledSkin",Tp_ScrollArrowUp_upSkin);
         this.scrollPane.setStyle("thumbDownSkin",Tp_ScrollThumb_downSkin);
         this.scrollPane.setStyle("thumbOverSkin",Tp_ScrollThumb_overSkin);
         this.scrollPane.setStyle("thumbUpSkin",Tp_ScrollThumb_upSkin);
         this.scrollPane.setStyle("thumbIcon",Tp_ScrollBar_thumbIcon);
         this.scrollPane.setStyle("trackDownSkin",Tp_ScrollTrack_skin);
         this.scrollPane.setStyle("trackOverSkin",Tp_ScrollTrack_skin);
         this.scrollPane.setStyle("trackUpSkin",Tp_ScrollTrack_skin);
         this.scrollPane.setStyle("trackDisabledSkin",Tp_ScrollTrack_skin);
         this.scrollPane.source = this.dropList;
         this.clickHelper = new ClickHelper(this.dropBar);
      }
      
      private function setFinishSp() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < AoqiGuideData.instance.getCurrentDefineId())
         {
            (this.finishSpList[_loc1_] as Sprite).visible = true;
            _loc1_++;
         }
         if(AoqiGuideData.instance.hasGetCurrentBonus())
         {
            (this.finishSpList[_loc1_] as Sprite).visible = true;
         }
      }
      
      private function initListener() : void
      {
         this.clickHelper.regClickFunc("btnDrop",this.showDropList);
         this.clickHelper.regRegexFunc("btnJumpPage_[0-9]",this.jumpPage);
      }
      
      private function showDropList() : void
      {
         if(!this.isShowing)
         {
            this.setFinishSp();
            this.scrollPane.visible = true;
            this.mcBack.visible = true;
            this.isShowing = true;
         }
         else
         {
            this.scrollPane.visible = false;
            this.mcBack.visible = false;
            this.isShowing = false;
         }
      }
      
      private function dismissDropList() : void
      {
         this.scrollPane.visible = false;
         this.mcBack.visible = false;
      }
      
      private function jumpPage(param1:String) : void
      {
         this.isShowing = false;
         this.scrollPane.visible = false;
         this.mcBack.visible = false;
         var _loc2_:Array = param1.split("_");
         if(this.currentPage == int(_loc2_[1]))
         {
            return;
         }
         this.currentPage = int(_loc2_[1]);
         this.updateFightPower();
         dispatchEvent(new Event(ON_TITLE_CHANGE));
      }
      
      public function getCurrentPage() : int
      {
         return this.currentPage;
      }
      
      public function reset() : void
      {
         this.currentPage = AoqiGuideData.instance.getCurrentDefineId();
         this.updateFightPower();
      }
      
      public function updateFightPower() : void
      {
         McDigitHelper.updateMcNum("md",AoqiGuideData.instance.getGuideDefineById(this.currentPage)._fightPower,this.fightPower);
      }
   }
}

