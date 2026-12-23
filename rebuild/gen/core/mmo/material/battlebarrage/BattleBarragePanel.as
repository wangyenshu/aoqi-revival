// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebarrage
{
   import com.greensock.TweenLite;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.interfaces.material.battlebarrage.BattleBarrage;
   import mmo.interfaces.material.battlebarrage.BattleBarrageIconType;
   
   internal class BattleBarragePanel
   {
      
      private static const PAGE_NUM:int = 4;
      
      private static const ONCE_KEY:String = "battlebarrage_once_key";
      
      private var _res:Sprite;
      
      private var _allList:Array;
      
      private var _svc:BattleBarrageService;
      
      private var _page:int;
      
      private var _maxPage:int;
      
      private var _curList:int;
      
      private var _spMouseMoveHit:Sprite;
      
      private var _spChooseList:Sprite;
      
      private var _isShowing:Boolean;
      
      private var _effectTip:BattleBarrageEffectTips;
      
      private var _domain:ApplicationDomain;
      
      private var _mcBtnList:Vector.<MovieClip>;
      
      private var _listHitRect:Rectangle;
      
      private var _curSelect:int;
      
      public function BattleBarragePanel(param1:Sprite, param2:BattleBarrageService, param3:ApplicationDomain)
      {
         super();
         this._res = param1;
         this._svc = param2;
         this._domain = param3;
         this._allList = this._svc.getAllBarrage();
         this._allList = this._allList.sortOn("id",Array.NUMERIC | Array.DESCENDING);
         this._curList = 0;
         this.initSelect();
         this._page = 0;
         this._isShowing = false;
         this._effectTip = new BattleBarrageEffectTips(this._res.getChildByName("spEffectTip") as Sprite,this._svc,this._domain);
         this.hideEffectTips();
         this._spMouseMoveHit = this._res.getChildByName("spMouseMoveHit") as Sprite;
         this._spChooseList = this._res.getChildByName("spChooseList") as Sprite;
         this._spChooseList.y = this._spMouseMoveHit.y + this._spMouseMoveHit.height;
         this._spChooseList.x = this._spMouseMoveHit.x;
         this.setList();
         this.hideList();
         this.refresh();
         if(LocalStore.getValue(ONCE_KEY,UserInfo.userName) != null)
         {
            this._res["mcOnceTip"].visible = false;
         }
         var _loc4_:ClickHelper = new ClickHelper(this._res);
         _loc4_.regClickFunc("btnNext",this.onNext);
         _loc4_.regClickFunc("btnPrev",this.onPrev);
         _loc4_.regClickFunc("btnSetting",this.onSetting);
         _loc4_.regClickFunc("btnGoToGet",this.onGoToGet);
         _loc4_.regClickFuncWithTarget("btnSelect",this.onSelect);
         _loc4_.regClickFuncWithTarget("btnList",this.onList);
         this._res.addEventListener(Event.ADDED_TO_STAGE,this.afterAddToStage);
      }
      
      private function initSelect() : void
      {
         this._curSelect = this._svc.curUseIndex;
      }
      
      private function afterAddToStage(param1:Event) : void
      {
         this._res.removeEventListener(Event.ADDED_TO_STAGE,this.afterAddToStage);
         this._res.addEventListener(Event.REMOVED_FROM_STAGE,this.afterRemoveFromStage);
         this._res.stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
      }
      
      private function afterRemoveFromStage(param1:Event) : void
      {
         this._res.removeEventListener(Event.REMOVED_FROM_STAGE,this.afterAddToStage);
         this.dispose();
      }
      
      private function onNext() : void
      {
         ++this._page;
         this._page = Math.min(this._maxPage,this._page);
         this.updatePage();
      }
      
      private function onPrev() : void
      {
         --this._page;
         this._page = Math.max(0,this._page);
         this.updatePage();
      }
      
      private function onMouseMove(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         if(param1.target == this._spMouseMoveHit || this.isHitList())
         {
            if(!this._isShowing && this._spChooseList.alpha <= 0)
            {
               this.showList();
            }
            this.hideEffectTips();
         }
         else
         {
            this.hideList();
            if(Boolean(param1.target) && param1.target.name.indexOf("btnBarrage") == 0)
            {
               _loc2_ = int(param1.target.parent.name.split("_")[1]);
               this.showEffectTips(_loc2_);
            }
            else
            {
               this.hideEffectTips();
            }
         }
      }
      
      private function isHitList() : Boolean
      {
         return this._res.mouseX > this._listHitRect.x && this._res.mouseX < this._listHitRect.x + this._listHitRect.width && this._res.mouseY > this._listHitRect.y && this._res.mouseY < this._listHitRect.y + this._listHitRect.height;
      }
      
      private function onSetting() : void
      {
         LocalStore.setValue(ONCE_KEY,true,UserInfo.userName);
         this._res["mcOnceTip"].visible = false;
         new BattleBarrageSettingPanel(this._svc).show();
      }
      
      private function onGoToGet() : void
      {
         this._svc.gotoGet(BattleBarrage(this._allList[this._curList]).id);
      }
      
      private function onSelect(param1:InteractiveObject) : void
      {
         var goToGet:Function = null;
         var i:uint = 0;
         var target:InteractiveObject = param1;
         goToGet = function():void
         {
            _svc.gotoGet(BattleBarrage(_allList[_curList]).id);
         };
         var index:int = int(target.parent.name.split("_")[1]);
         index += this._page * PAGE_NUM;
         if(!this._svc.hasMaterial(BattleBarrage(this._allList[this._curList]).id))
         {
            BattleBarrageTipsPanel.showTip(BattleBarrageTipsPanel.NO_HAS,goToGet,function(param1:Sprite):void
            {
               param1["mc"].gotoAndStop(BattleBarrage(_allList[_curList]).isOnline ? 1 : 2);
            });
         }
         else
         {
            i = 1;
            if(BattleBarrage(this._allList[this._curList]).id != this._svc.curUseId)
            {
               this._curSelect = 0;
               this._curSelect |= i << index;
            }
            else if(this.hasSelect(index))
            {
               this._curSelect &= ~(i << index);
            }
            else
            {
               this._curSelect |= i << index;
            }
            this._svc.setUse(BattleBarrage(this._allList[this._curList]).id,this._curSelect,this.refresh,this.initSelect);
         }
      }
      
      private function refresh() : void
      {
         this.updateList();
         this.updatePage();
      }
      
      private function onList(param1:InteractiveObject) : void
      {
         var _loc2_:int = int(param1.parent.name.split("_")[1]);
         this._curList = _loc2_;
         this._page = 0;
         this.refresh();
      }
      
      private function dispose() : void
      {
         this._effectTip.dispose();
         this._effectTip = null;
         this._res.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
      }
      
      private function showList() : void
      {
         var complete:Function = null;
         complete = function():void
         {
            TweenLite.killTweensOf(_spChooseList);
            _isShowing = false;
         };
         this._isShowing = true;
         TweenLite.to(this._spChooseList,0.3,{
            "alpha":1,
            "scaleY":1,
            "onComplete":complete
         });
      }
      
      private function hideList() : void
      {
         if(this._isShowing)
         {
            TweenLite.killTweensOf(this._spChooseList);
            this._isShowing = false;
         }
         this._spChooseList.alpha = 0;
         this._spChooseList.scaleY = 0.2;
      }
      
      private function updatePage() : void
      {
         var _loc4_:int = 0;
         var _loc5_:Sprite = null;
         if(this._page == 0)
         {
            DisplayUtil.applyGray(this._res["btnPrev"]);
         }
         else
         {
            DisplayUtil.clearFilters(this._res["btnPrev"]);
         }
         if(this._page == this._maxPage)
         {
            DisplayUtil.applyGray(this._res["btnNext"]);
         }
         else
         {
            DisplayUtil.clearFilters(this._res["btnNext"]);
         }
         var _loc1_:Array = BattleBarrage(this._allList[this._curList]).wordList;
         var _loc2_:Array = _loc1_.slice(this._page * PAGE_NUM,(this._page + 1) * PAGE_NUM);
         var _loc3_:int = 0;
         while(_loc3_ < PAGE_NUM)
         {
            if(_loc3_ >= _loc2_.length)
            {
               this._res["spItem_" + _loc3_].visible = false;
            }
            else
            {
               this._res["spItem_" + _loc3_].visible = true;
               _loc4_ = this._page * PAGE_NUM + _loc3_;
               if(BattleBarrage(this._allList[this._curList]).id == this._svc.curUseId && this.hasSelect(_loc4_))
               {
                  this._res["spItem_" + _loc3_]["mcSelect"].gotoAndStop(1);
               }
               else
               {
                  this._res["spItem_" + _loc3_]["mcSelect"].gotoAndStop(2);
               }
               DisplayUtil.clearContainer(this._res["spItem_" + _loc3_]["spBarrage"]);
               _loc5_ = this._svc.getBarrageRes(BattleBarrageIconType.NORMAL,BattleBarrage(this._allList[this._curList]).id,_loc4_,0,0,this._domain);
               this._res["spItem_" + _loc3_]["spBarrage"].addChild(_loc5_);
               Sprite(this._res["spItem_" + _loc3_]["spBarrage"]).mouseChildren = false;
            }
            _loc3_++;
         }
         this._res["txtPage"].text = this._page + 1 + "/" + (this._maxPage + 1);
      }
      
      private function hasSelect(param1:int) : Boolean
      {
         return (1 & this._curSelect >> param1) != 0;
      }
      
      private function updateList() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this._allList.length)
         {
            this._mcBtnList[_loc1_].gotoAndStop(_loc1_ == this._curList ? 2 : 1);
            _loc1_++;
         }
         this._res["txtCurList"].text = BattleBarrage(this._allList[this._curList]).name;
         if(this._svc.hasMaterial(BattleBarrage(this._allList[this._curList]).id))
         {
            this._res["mcState"].gotoAndStop(3);
         }
         else if(BattleBarrage(this._allList[this._curList]).isOnline)
         {
            this._res["mcState"].gotoAndStop(2);
         }
         else
         {
            this._res["mcState"].gotoAndStop(1);
         }
         this._maxPage = Math.ceil(BattleBarrage(this._allList[this._curList]).length / PAGE_NUM) - 1;
      }
      
      private function setList() : void
      {
         var _loc2_:MovieClip = null;
         this._mcBtnList = new Vector.<MovieClip>(this._allList.length);
         var _loc1_:int = 0;
         while(_loc1_ < this._allList.length)
         {
            _loc2_ = InstanceUtil.getInstance("mmo.material.battlebarrage.ListBtn",this._domain);
            _loc2_.name = "mcBtnList_" + _loc1_;
            this._mcBtnList[_loc1_] = _loc2_;
            TextField(_loc2_["txtName"]).text = this._allList[_loc1_].name;
            TextField(_loc2_["txtName"]).mouseEnabled = false;
            this._spChooseList.addChild(_loc2_);
            _loc2_.x = 4;
            _loc2_.y = 4 + _loc1_ * 19;
            _loc1_++;
         }
         this._listHitRect = new Rectangle(this._spChooseList.x,this._spChooseList.y,this._spChooseList.width,this._spChooseList.height);
      }
      
      private function showEffectTips(param1:int) : void
      {
         param1 = this._page * PAGE_NUM + param1;
         this._effectTip.show(this._allList[this._curList],param1);
      }
      
      private function hideEffectTips() : void
      {
         this._effectTip.hide();
      }
   }
}

