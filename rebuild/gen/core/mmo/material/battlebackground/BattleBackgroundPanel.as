// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebackground
{
   import com.adobe.utils.StringUtil;
   import com.greensock.TweenLite;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import mmo.common.InstanceUtil;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.aoqi.tip.AQTipEnum;
   import mmo.common.aoqi.tip.AQTipPanel;
   import mmo.common.dialog.common.strategy.PageComponentStrategy;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.material.battlebackground.BattleBackground;
   import mmo.interfaces.material.battlebackground.IBattleBackgroundService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.play.globalfunctions.forSvc;
   
   internal class BattleBackgroundPanel extends AQPanel
   {
      
      private static const CELLS_PER_PAGE:int = 9;
      
      private static const FILTERS_ARR:Array = ["全部","已拥有","已绝版"];
      
      private var _container:Sprite;
      
      private var _pageComS:PageComponentStrategy;
      
      private var _bgSvc:IBattleBackgroundService = forSvc(IBattleBackgroundService);
      
      private var _spMouseMoveHit:Sprite;
      
      private var _spChooseList:Sprite;
      
      private var _curFilterType:int;
      
      private var _mcBtnList:Vector.<MovieClip>;
      
      private var _listHitRect:Rectangle;
      
      private var _isShowingFilter:Boolean;
      
      public function BattleBackgroundPanel(param1:Sprite)
      {
         super("material/battlebackground_res","mmo.material.battlebackground.BattleBackgroundPanel");
         this._container = param1;
      }
      
      override protected function addToStage() : void
      {
         if(Boolean(this._container))
         {
            this._container.addChild(this);
            this.afterAddToStage();
            applyThen();
         }
         else
         {
            super.addToStage();
         }
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["btnDisplayPreference"] = function():void
         {
            new BattleBackgroundPreferencePanel().show(domain);
         };
         map["~_I~btnList"] = function(param1:int):void
         {
            _curFilterType = param1;
            setFilter();
         };
         map["btnBgUp"] = function():void
         {
            new AQTipPanel("material/battlebackground_res","mmo.material.battlebackground.Tips",false,AQTipEnum.enum(2)).show(domain);
         };
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         bind(CommonEventDispatcher.instance,"battlebackground_chosen_update",function(param1:Event):void
         {
            new AQTipPanel("material/battlebackground_res","mmo.material.battlebackground.Tips",false,AQTipEnum.enum(1)).show(domain);
            updatePage();
         });
      }
      
      override protected function afterAddToStage() : void
      {
         super.afterAddToStage();
         bind(res,MouseEvent.MOUSE_MOVE,this.onMove);
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.initPage();
         this.initFilter();
      }
      
      private function initFilter() : void
      {
         var _loc2_:MovieClip = null;
         this._curFilterType = 0;
         this._spMouseMoveHit = getChild("spMouseMoveHit");
         this._spChooseList = getChild("spChooseList");
         this._spChooseList.y = this._spMouseMoveHit.y + this._spMouseMoveHit.height;
         this._spChooseList.x = this._spMouseMoveHit.x;
         this._mcBtnList = new Vector.<MovieClip>(FILTERS_ARR.length);
         var _loc1_:int = 0;
         while(_loc1_ < FILTERS_ARR.length)
         {
            _loc2_ = InstanceUtil.getInstance("mmo.material.battlebackground.ListBtn",domain);
            _loc2_.name = "mcBtnList_" + _loc1_;
            this._mcBtnList[_loc1_] = _loc2_;
            setText([_loc2_,"txtName"],FILTERS_ARR[_loc1_]);
            setMouseState([_loc2_,"txtName"]);
            this._spChooseList.addChild(_loc2_);
            _loc2_.x = 4;
            _loc2_.y = 4 + _loc1_ * 19;
            _loc1_++;
         }
         this._listHitRect = new Rectangle(this._spChooseList.x,this._spChooseList.y,this._spChooseList.width,this._spChooseList.height);
         this.hideList();
         this.setFilter();
      }
      
      private function initPage() : void
      {
         var bg:Array;
         this._pageComS = new PageComponentStrategy([],null,CELLS_PER_PAGE);
         this._pageComS.setCellRenderer(BackgroundCell);
         addStrategy(this._pageComS);
         bg = this._bgSvc.getAllBackground();
         bg = bg.filter(function(param1:BattleBackground, param2:*, param3:*):*
         {
            return param1.isShow;
         });
         this._pageComS.updateData(bg,1,true);
      }
      
      private function updatePage() : void
      {
         this._pageComS.updateCurrentPage();
      }
      
      private function setFilter() : void
      {
         var i:int;
         var bgs:Array;
         setText("txtCurFilter",FILTERS_ARR[this._curFilterType]);
         i = 0;
         while(i < FILTERS_ARR.length)
         {
            this._mcBtnList[i].gotoAndStop(i == this._curFilterType ? 2 : 1);
            i++;
         }
         bgs = this._bgSvc.getAllBackground().filter(function(param1:BattleBackground, param2:*, param3:*):*
         {
            return param1.isShow;
         });
         switch(this._curFilterType)
         {
            case 1:
               bgs = bgs.filter(function(param1:BattleBackground, ... rest):Boolean
               {
                  return _bgSvc.hasObtained(param1.id);
               });
               break;
            case 2:
               bgs = bgs.filter(function(param1:BattleBackground, ... rest):Boolean
               {
                  return !param1.isOnline && Boolean(getBgIsLimit(param1));
               });
         }
         this._pageComS.updateData(bgs,1,true);
      }
      
      public function getBgIsLimit(param1:BattleBackground) : *
      {
         var isPetOnLine:* = undefined;
         var bg:BattleBackground = param1;
         if(bg.petIds.length > 0)
         {
            isPetOnLine = bg.petIds.every(function(param1:*, param2:*, param3:*):*
            {
               var _loc4_:* = forSvc(IPetDictionaryDataService);
               var _loc5_:* = _loc4_.getDataItemByRaceId(param1);
               return StringUtil.isNullOrEmpty(_loc5_.sendPlaceA);
            });
         }
         else
         {
            isPetOnLine = bg.groupIds.every(function(param1:*, param2:*, param3:*):*
            {
               var _loc4_:* = forSvc(IChangePetSkinService);
               var _loc5_:* = _loc4_.getRaceIdByGroupId(param1);
               var _loc6_:* = forSvc(IPetDictionaryDataService);
               var _loc7_:* = _loc6_.getDataItemByRaceId(_loc5_);
               return StringUtil.isNullOrEmpty(_loc7_.sendPlaceA);
            });
         }
         return isPetOnLine;
      }
      
      private function showList() : void
      {
         var complete:Function = null;
         complete = function():void
         {
            TweenLite.killTweensOf(_spChooseList);
            _isShowingFilter = false;
         };
         this._isShowingFilter = true;
         TweenLite.to(this._spChooseList,0.3,{
            "alpha":1,
            "scaleY":1,
            "onComplete":complete
         });
      }
      
      private function hideList() : void
      {
         if(this._isShowingFilter)
         {
            TweenLite.killTweensOf(this._spChooseList);
            this._isShowingFilter = false;
         }
         this._spChooseList.alpha = 0;
         this._spChooseList.scaleY = 0.2;
      }
      
      private function onMove(param1:MouseEvent) : void
      {
         if(param1.target == this._spMouseMoveHit || this.isHitList())
         {
            if(!this._isShowingFilter && this._spChooseList.alpha <= 0)
            {
               this.showList();
            }
         }
         else
         {
            this.hideList();
         }
      }
      
      private function isHitList() : Boolean
      {
         return getChild("").mouseX > this._listHitRect.x && getChild("").mouseX < this._listHitRect.x + this._listHitRect.width && getChild("").mouseY > this._listHitRect.y && getChild("").mouseY < this._listHitRect.y + this._listHitRect.height;
      }
   }
}

