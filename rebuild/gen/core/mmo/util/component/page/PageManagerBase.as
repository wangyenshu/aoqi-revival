// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.page
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   
   public class PageManagerBase extends MovieClip
   {
      
      public static const onPageChanged:* = "onPageChanged";
      
      private var _gray:Boolean;
      
      private var _pageSize:int = 0;
      
      private var _recordCount:int = -1;
      
      private var _pageCount:int;
      
      private var _pageIndex:int = 0;
      
      public function PageManagerBase(param1:int, param2:Boolean = true)
      {
         super();
         this._pageSize = param1;
         this._gray = param2;
         this.addEventListener(MouseEvent.CLICK,this.onClick);
      }
      
      protected function getPageInfo() : String
      {
         if(this.pageCount > 0)
         {
            return this._pageIndex + 1 + "/" + this._pageCount;
         }
         return "1/1";
      }
      
      protected function onPageChange() : void
      {
      }
      
      public function get recordCount() : int
      {
         return this._recordCount;
      }
      
      public function set recordCount(param1:int) : void
      {
         this.setRecordFirstPage(param1,0);
      }
      
      public function setRecordFirstPage(param1:int, param2:int) : void
      {
         this._recordCount = param1;
         this._pageCount = Math.ceil(param1 / this._pageSize);
         this.pageIndex = param2;
      }
      
      public function reset() : void
      {
         this.pageIndex = 0;
      }
      
      public function get pageIndex() : int
      {
         return this._pageIndex;
      }
      
      public function set pageIndex(param1:int) : void
      {
         if(param1 < 0 || param1 >= this._pageCount)
         {
            return;
         }
         this._pageIndex = param1;
         this.onChanging();
      }
      
      public function get pageCount() : int
      {
         return this._pageCount;
      }
      
      public function get firstItemIndex() : int
      {
         return this._pageIndex * this._pageSize;
      }
      
      public function get lastItemIndex() : int
      {
         var _loc1_:int = (this._pageIndex + 1) * this._pageSize;
         if(_loc1_ > this._recordCount)
         {
            _loc1_ = this._recordCount;
         }
         return _loc1_;
      }
      
      public function get buttonGray() : Boolean
      {
         return this._gray;
      }
      
      public function gotoNextPage() : void
      {
         this.pageIndex += 1;
      }
      
      public function gotoPrevPage() : void
      {
         this.pageIndex -= 1;
      }
      
      public function gotoLastPage() : void
      {
         this.pageIndex = this.pageCount - 1;
      }
      
      public function gotoFirstPage() : void
      {
         this.pageIndex = 0;
      }
      
      protected function getChildByNameExt(param1:String) : *
      {
         return this.getChildByName(param1);
      }
      
      private function onClick(param1:MouseEvent) : void
      {
         var _loc2_:SimpleButton = param1.target as SimpleButton;
         if(_loc2_ == null || this.pageCount <= 1)
         {
            return;
         }
         switch(_loc2_.name)
         {
            case "btnNext":
               this.gotoNextPage();
               break;
            case "btnLast":
               this.gotoLastPage();
               break;
            case "btnPrev":
               this.gotoPrevPage();
               break;
            case "btnFirst":
               this.gotoFirstPage();
         }
      }
      
      private function onChanging() : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:Boolean = false;
         if(this.pageCount > 0)
         {
            _loc2_ = this.pageIndex == 0;
            _loc3_ = this.pageIndex >= this.pageCount - 1;
            this.setButtonEnabled("btnNext",!_loc3_);
            this.setButtonEnabled("btnLast",!_loc3_);
            this.setButtonEnabled("btnPrev",!_loc2_);
            this.setButtonEnabled("btnFirst",!_loc2_);
         }
         var _loc1_:TextField = this.getChildByNameExt("txtPageInfo") as TextField;
         if(_loc1_ != null)
         {
            _loc1_.text = this.getPageInfo();
         }
         this.onPageChange();
         this.dispatchEvent(new Event(onPageChanged));
      }
      
      protected function setButtonEnabled(param1:String, param2:Boolean) : void
      {
         var _loc3_:SimpleButton = this.getChildByNameExt(param1) as SimpleButton;
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.mouseEnabled = param2;
         if(this._gray)
         {
            if(param2)
            {
               DisplayUtil.clearFilters(_loc3_);
            }
            else
            {
               DisplayUtil.applyGray(_loc3_);
            }
         }
      }
      
      public function dispose() : void
      {
         this.removeEventListener(MouseEvent.CLICK,this.onClick);
      }
   }
}

