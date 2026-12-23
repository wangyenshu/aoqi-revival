// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.page
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   
   public class PagingViewUtil
   {
      
      private var _perPageNum:int;
      
      private var _txtPage:TextField;
      
      private var _btnPrev:SimpleButton;
      
      private var _btnNext:SimpleButton;
      
      private var _btnFirst:SimpleButton;
      
      private var _btnLast:SimpleButton;
      
      private var _currentPage:int;
      
      private var _totalPage:int;
      
      private var _changePageCall:Function;
      
      private var _pageData:Array;
      
      public function PagingViewUtil(param1:Sprite, param2:int, param3:*, param4:Function, param5:int = 1)
      {
         super();
         this._perPageNum = param2;
         if(param3 is int)
         {
            this._totalPage = Math.ceil(param3 / param2);
         }
         if(param3 is Array)
         {
            this._pageData = param3;
            this._totalPage = Math.ceil(this._pageData.length / param2);
         }
         if(this._totalPage == 0)
         {
            this._totalPage = 1;
         }
         this._currentPage = param5;
         this._txtPage = param1["txtPage"];
         this._btnPrev = param1["btnPrev"];
         this._btnNext = param1["btnNext"];
         this._btnFirst = param1["btnFirst"];
         this._btnLast = param1["btnLast"];
         this._changePageCall = param4;
         this.initListeners();
         this.refreshPage();
      }
      
      private function initListeners() : void
      {
         this._btnPrev.addEventListener(MouseEvent.CLICK,this.onClickChangePage);
         this._btnNext.addEventListener(MouseEvent.CLICK,this.onClickChangePage);
         if(Boolean(this._btnFirst))
         {
            this._btnFirst.addEventListener(MouseEvent.CLICK,this.onClickChangePage);
         }
         if(Boolean(this._btnLast))
         {
            this._btnLast.addEventListener(MouseEvent.CLICK,this.onClickChangePage);
         }
      }
      
      private function onClickChangePage(param1:MouseEvent) : void
      {
         switch(param1.currentTarget)
         {
            case this._btnFirst:
               this._currentPage = 1;
               break;
            case this._btnPrev:
               --this._currentPage;
               break;
            case this._btnNext:
               ++this._currentPage;
               break;
            case this._btnLast:
               this._currentPage = this._totalPage;
         }
         this.refreshPage();
      }
      
      private function refreshPage() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         this.refreshButton();
         this._txtPage.text = this._currentPage + "/" + this._totalPage;
         if(this._changePageCall != null)
         {
            if(Boolean(this._pageData))
            {
               _loc1_ = (this._currentPage - 1) * this._perPageNum;
               _loc2_ = _loc1_ + this._perPageNum;
               if(_loc2_ > this._pageData.length)
               {
                  _loc2_ = int(this._pageData.length);
               }
               _loc3_ = [];
               while(_loc1_ < _loc2_)
               {
                  _loc3_.push(this._pageData[_loc1_]);
                  _loc1_++;
               }
               this._changePageCall.apply(null,[_loc3_]);
            }
            else
            {
               this._changePageCall.apply(null,[this._currentPage]);
            }
         }
      }
      
      private function refreshButton() : void
      {
         this.setButtonEnabled(this._btnPrev,this._currentPage > 1);
         this.setButtonEnabled(this._btnNext,this._currentPage < this._totalPage);
         if(Boolean(this._btnFirst))
         {
            this.setButtonEnabled(this._btnFirst,this._currentPage != 1);
         }
         if(Boolean(this._btnLast))
         {
            this.setButtonEnabled(this._btnLast,this._currentPage != this._totalPage);
         }
      }
      
      private function setButtonEnabled(param1:SimpleButton, param2:Boolean) : void
      {
         if(param2)
         {
            DisplayUtil.clearFilters(param1);
         }
         else
         {
            DisplayUtil.applyGray(param1);
         }
         param1.mouseEnabled = param2;
      }
      
      public function dispose() : void
      {
         this._btnPrev.removeEventListener(MouseEvent.CLICK,this.onClickChangePage);
         this._btnNext.removeEventListener(MouseEvent.CLICK,this.onClickChangePage);
         if(Boolean(this._btnFirst))
         {
            this._btnFirst.removeEventListener(MouseEvent.CLICK,this.onClickChangePage);
         }
         if(Boolean(this._btnLast))
         {
            this._btnLast.removeEventListener(MouseEvent.CLICK,this.onClickChangePage);
         }
      }
   }
}

