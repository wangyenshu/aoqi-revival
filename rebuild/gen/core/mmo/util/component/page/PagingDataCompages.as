// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.page
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.util.component.infosp.InfoSp;
   
   public class PagingDataCompages
   {
      
      private var NumPerPage:int = 10;
      
      private var totalPageNum:int = 100;
      
      private var _isOverlapCacheDatas:Boolean = false;
      
      private var _res:MovieClip;
      
      private var _pagingDataPageComponent:PagingDataPageComponent;
      
      private var _infoSps:Array = [];
      
      private var _getHandler:Function;
      
      private var _selfUpdateHandler:Function;
      
      public function PagingDataCompages(param1:MovieClip, param2:int = 10, param3:int = 100, param4:Sprite = null)
      {
         var _loc7_:Sprite = null;
         var _loc8_:InfoSp = null;
         super();
         this._res = param1;
         this.NumPerPage = param2;
         this.totalPageNum = param3;
         this._pagingDataPageComponent = new PagingDataPageComponent(this._res["btnL"],this._res["btnR"],this._res["txtCount"],this._res["btnFirst"],this._res["btnLast"],param3);
         this._pagingDataPageComponent.addEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onChangePage);
         this._pagingDataPageComponent.setJumpPage(this._res["btnJumpPage"],param3);
         var _loc5_:Sprite = param4 == null ? this._res : param4;
         var _loc6_:int = 0;
         while(_loc6_ < this.NumPerPage)
         {
            _loc7_ = _loc5_["info" + _loc6_] as Sprite;
            if(_loc7_ == null)
            {
               break;
            }
            _loc8_ = new InfoSp(_loc7_);
            _loc8_.dismiss(false);
            this._infoSps.push(_loc8_);
            _loc6_++;
         }
      }
      
      public function get pagingDataPageComponent() : PagingDataPageComponent
      {
         return this._pagingDataPageComponent;
      }
      
      public function set isOverlapCacheDatas(param1:Boolean) : void
      {
         this._isOverlapCacheDatas = param1;
      }
      
      private function onChangePage(param1:PageComponentEvent) : void
      {
         this.updateCurPageCommponents();
      }
      
      public function updateCurPageCommponents(param1:Function = null, param2:Boolean = false) : void
      {
         var cacheAndUpdateData:Function = null;
         var infoSp:InfoSp = null;
         var callback:Function = param1;
         var isForceUpdateData:Boolean = param2;
         cacheAndUpdateData = function(param1:Array):void
         {
            _pagingDataPageComponent.cacheCurrentPageData(param1);
            updateData(callback);
         };
         var index:int = 0;
         while(index < this._infoSps.length)
         {
            infoSp = this._infoSps[index] as InfoSp;
            infoSp.dismiss(false);
            index++;
         }
         if(isForceUpdateData)
         {
            this._getHandler.apply(null,[cacheAndUpdateData]);
            return;
         }
         if(!this._isOverlapCacheDatas && this._pagingDataPageComponent.getCurrentPageData() != null)
         {
            this.updateData(callback);
         }
         else
         {
            this._getHandler.apply(null,[cacheAndUpdateData]);
         }
      }
      
      public function addGetPageDataByServerFunc(param1:Function) : void
      {
         this._getHandler = param1;
      }
      
      public function addSelfUpdateCompoentFunc(param1:Function) : void
      {
         this._selfUpdateHandler = param1;
      }
      
      private function updateData(param1:Function = null) : void
      {
         var _loc4_:InfoSp = null;
         var _loc2_:Array = this._pagingDataPageComponent.getCurrentPageData();
         var _loc3_:int = 0;
         while(_loc3_ < this._infoSps.length)
         {
            _loc4_ = this._infoSps[_loc3_] as InfoSp;
            if(_loc3_ < _loc2_.length)
            {
               _loc4_.dismiss(true);
               _loc4_.show(_loc2_[_loc3_]);
            }
            _loc3_++;
         }
         if(param1 != null)
         {
            param1.apply();
         }
         if(this._selfUpdateHandler != null)
         {
            this._selfUpdateHandler.apply();
         }
      }
      
      public function dispose() : void
      {
         this._pagingDataPageComponent.removeEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onChangePage);
         this._pagingDataPageComponent.disposeComponent();
         this._pagingDataPageComponent = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._infoSps.length)
         {
            this._infoSps[_loc1_] = null;
            _loc1_++;
         }
         this._infoSps = null;
      }
   }
}

