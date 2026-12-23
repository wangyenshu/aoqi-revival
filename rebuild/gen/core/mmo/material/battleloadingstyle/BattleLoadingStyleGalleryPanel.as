// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battleloadingstyle
{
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
   import mmo.interfaces.material.battleloadingstyle.BattleLoadingStyle;
   import mmo.interfaces.material.battleloadingstyle.IBattleLoadingStyleService;
   import mmo.play.globalfunctions.forSvc;
   
   internal class BattleLoadingStyleGalleryPanel extends AQPanel
   {
      
      private static const CELLS_PER_PAGE:int = 9;
      
      private static const FILTERS_ARR:Array = ["全部","已拥有","已绝版"];
      
      private var _container:Sprite;
      
      private var _pageComS:PageComponentStrategy;
      
      private var _curFilterType:int;
      
      private var _spMouseMoveHit:Sprite;
      
      private var _spChooseList:Sprite;
      
      private var _isShowingFilter:Boolean;
      
      private var _mcBtnList:Vector.<MovieClip>;
      
      private var _listHitRect:Rectangle;
      
      private var _blsSvc:IBattleLoadingStyleService = forSvc(IBattleLoadingStyleService);
      
      public function BattleLoadingStyleGalleryPanel(param1:Sprite)
      {
         super("material/battleloadingstyle_res","mmo.material.battleloadingstyle.BattleLoadingStyleGallery");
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
            new BattleLoadingStylePreferencePanel().show(domain);
         };
         map["~_I~btnList"] = function(param1:int):void
         {
            _curFilterType = param1;
            setFilter();
         };
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         bind(CommonEventDispatcher.instance,"battleloadingstyle_chosen_update",function(param1:Event):void
         {
            new AQTipPanel("material/battleloadingstyle_res","mmo.material.battleloadingstyle.Tips",false,AQTipEnum.enum(1)).show(domain);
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
         setVisible("btnDisplayPreference",false);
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
            _loc2_ = InstanceUtil.getInstance("mmo.material.battleloadingstyle.ListBtn",domain);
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
         this._pageComS = new PageComponentStrategy([],null,CELLS_PER_PAGE);
         this._pageComS.setCellRenderer(LoadingStyleCell);
         addStrategy(this._pageComS);
      }
      
      private function updatePage() : void
      {
         this._pageComS.updateCurrentPage();
      }
      
      private function setFilter() : void
      {
         var i:int;
         var styles:Array;
         setText("txtCurFilter",FILTERS_ARR[this._curFilterType]);
         i = 0;
         while(i < FILTERS_ARR.length)
         {
            this._mcBtnList[i].gotoAndStop(i == this._curFilterType ? 2 : 1);
            i++;
         }
         styles = this._blsSvc.getAllStyle();
         switch(this._curFilterType)
         {
            case 1:
               styles = styles.filter(function(param1:BattleLoadingStyle, ... rest):Boolean
               {
                  return hasObtained(param1.id);
               });
               break;
            case 2:
               styles = styles.filter(function(param1:BattleLoadingStyle, ... rest):Boolean
               {
                  return !param1.isOnline || hasObtained(param1.id);
               });
         }
         this._pageComS.updateData(styles,1,true);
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
      
      private function hasObtained(param1:int) : Boolean
      {
         if(param1 == 1)
         {
            return true;
         }
         return Boolean(this._blsSvc.getMyMaterialById(param1)) && this._blsSvc.getMyMaterialById(param1).quantity > 0;
      }
   }
}

