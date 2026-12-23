// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.page
{
   import com.fairygui.GButton;
   import flash.display.DisplayObject;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.FocusEvent;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   import mmo.common.DisplayUtil;
   
   public class PagingDataPageComponent extends EventDispatcher
   {
      
      public static const DEFAULT_PAGE_DATA_TYPE:String = "default";
      
      public static const DEFAULT_MAX_PAGEVALUE:int = 999;
      
      private var curDataType:String = "default";
      
      private var pageDataMap:Object = {};
      
      private var totalPageMap:Object = {};
      
      private var pageDatas:Dictionary;
      
      private var prevBtn:*;
      
      private var nextBtn:*;
      
      private var pageText:*;
      
      private var pageTextFormat:String;
      
      private var btnGray:Boolean;
      
      private var firstPageBtn:*;
      
      private var lastPageBtn:*;
      
      private var btnJumpPage:*;
      
      private var currentPage:int;
      
      public function PagingDataPageComponent(param1:*, param2:*, param3:*, param4:* = null, param5:* = null, param6:int = 1)
      {
         super();
         this.prevBtn = param1 == null ? new SimpleButton() : param1;
         this.nextBtn = param2 == null ? new SimpleButton() : param2;
         this.firstPageBtn = param4 == null ? new SimpleButton() : param4;
         this.lastPageBtn = param5 == null ? new SimpleButton() : param5;
         this.pageText = param3 == null ? new TextField() : param3;
         this.pageDatas = new Dictionary(false);
         this.pageDataMap[DEFAULT_PAGE_DATA_TYPE] = this.pageDatas;
         this.currentPage = 1;
         this.totalPageMap[this.curDataType] = param6;
         this.setPageTextFormat();
         this.setBtnDisableStyle();
         this.initBtn();
         this.initPageText();
      }
      
      public function get getTotalPage() : int
      {
         var _loc1_:int = int(this.totalPageMap[this.curDataType]);
         return _loc1_ <= 0 ? 1 : _loc1_;
      }
      
      public function updateTotalPage(param1:int) : void
      {
         this.totalPageMap[this.curDataType] = param1;
         this.refreshBtn();
         this.refreshPageText();
      }
      
      public function get getCurrentPage() : int
      {
         return this.currentPage;
      }
      
      private function initPageText() : void
      {
         this.pageText.addEventListener(Event.CHANGE,this.onChangeText);
         this.pageText.addEventListener(FocusEvent.FOCUS_IN,this.onFocusInPageText);
      }
      
      public function setJumpPage(param1:DisplayObject, param2:int = 999) : void
      {
         if(param1 == null)
         {
            return;
         }
         this.pageText.addEventListener(Event.CHANGE,this.onChangeText);
         this.pageText.addEventListener(FocusEvent.FOCUS_IN,this.onFocusInPageText);
         this.btnJumpPage = param1;
         this.btnJumpPage.addEventListener(MouseEvent.CLICK,this.onJumpPageClick);
      }
      
      public function setPageTextFormat(param1:String = "{0}/{1}") : void
      {
         if(param1.indexOf("{0}") < 0 || param1.indexOf("{1}") < 0)
         {
            throw new Error("pageTextFormat error:" + param1);
         }
         this.pageTextFormat = param1;
         this.refreshPageText();
      }
      
      public function setBtnDisableStyle(param1:Boolean = true) : void
      {
         this.btnGray = param1;
         this.refreshBtn();
      }
      
      private function refreshPageText() : void
      {
         if(this.pageText == null)
         {
            return;
         }
         var _loc1_:String = this.pageTextFormat.replace("{0}",this.currentPage.toString()).replace("{1}",this.getTotalPage.toString());
         this.pageText.text = _loc1_;
      }
      
      private function initBtn() : void
      {
         this.prevBtn.addEventListener(MouseEvent.CLICK,this.onClickPrev);
         this.nextBtn.addEventListener(MouseEvent.CLICK,this.onClickNext);
         if(this.firstPageBtn != null)
         {
            this.firstPageBtn.addEventListener(MouseEvent.CLICK,this.onClickFirst);
         }
         if(this.lastPageBtn != null)
         {
            this.lastPageBtn.addEventListener(MouseEvent.CLICK,this.onClickLast);
         }
      }
      
      private function onFocusInPageText(param1:FocusEvent) : void
      {
         if(this.pageText is TextField)
         {
            this.pageText.setSelection(0,this.pageText.length);
         }
      }
      
      private function onChangeText(param1:Event) : void
      {
         var _loc3_:int = 0;
         var _loc2_:int = parseInt(this.pageText.text);
         if(_loc2_ > this.getTotalPage)
         {
            _loc3_ = this.getTotalPage;
         }
         else if(_loc2_ < 1)
         {
            _loc3_ = 1;
         }
         else
         {
            _loc3_ = _loc2_;
         }
         var _loc4_:Boolean = false;
         if(this.currentPage != _loc3_)
         {
            _loc4_ = true;
         }
         this.currentPage = _loc3_;
         this.pageText.text = _loc3_.toString();
         this.refreshPageText();
         if(_loc4_)
         {
            this.dispatchEvent(new PageComponentEvent(PageComponentEvent.ON_PAGE_CHANGE,{}));
         }
      }
      
      private function refreshBtn() : void
      {
         if(this.btnGray)
         {
            if(this.currentPage <= 1)
            {
               DisplayUtil.applyGray(this.prevBtn);
               this.setBtnEnable(this.prevBtn,false);
               if(this.firstPageBtn != null)
               {
                  DisplayUtil.applyGray(this.firstPageBtn);
                  this.setBtnEnable(this.firstPageBtn,false);
               }
            }
            else
            {
               DisplayUtil.clearFilters(this.prevBtn);
               if(this.firstPageBtn != null)
               {
                  DisplayUtil.clearFilters(this.firstPageBtn);
                  this.setBtnEnable(this.firstPageBtn,true);
               }
               this.setBtnEnable(this.prevBtn,true);
            }
            if(this.currentPage >= this.getTotalPage)
            {
               DisplayUtil.applyGray(this.nextBtn);
               this.setBtnEnable(this.nextBtn,false);
               if(this.lastPageBtn != null)
               {
                  DisplayUtil.applyGray(this.lastPageBtn);
                  this.setBtnEnable(this.lastPageBtn,false);
               }
            }
            else
            {
               DisplayUtil.clearFilters(this.nextBtn);
               if(this.lastPageBtn != null)
               {
                  DisplayUtil.clearFilters(this.lastPageBtn);
                  this.setBtnEnable(this.lastPageBtn,true);
               }
               this.setBtnEnable(this.nextBtn,true);
            }
         }
      }
      
      private function setBtnEnable(param1:*, param2:Boolean) : void
      {
         if(param1 is Sprite)
         {
            Sprite(param1).buttonMode = param2;
         }
         else if(param1 is SimpleButton)
         {
            SimpleButton(param1).enabled = param2;
         }
         else if(param1 is GButton)
         {
            GButton(param1).enabled = param2;
         }
      }
      
      private function onClickPrev(param1:MouseEvent) : void
      {
         if(this.currentPage <= 1)
         {
            return;
         }
         --this.currentPage;
         this.refreshBtn();
         this.refreshPageText();
         this.dispatchEvent(new PageComponentEvent(PageComponentEvent.ON_PAGE_CHANGE,{}));
      }
      
      private function onClickNext(param1:MouseEvent) : void
      {
         if(this.currentPage >= this.getTotalPage)
         {
            return;
         }
         ++this.currentPage;
         this.refreshBtn();
         this.refreshPageText();
         this.dispatchEvent(new PageComponentEvent(PageComponentEvent.ON_PAGE_CHANGE,{}));
      }
      
      private function onClickFirst(param1:MouseEvent) : void
      {
         if(this.currentPage == 1)
         {
            return;
         }
         this.setCurrentPage(1);
      }
      
      private function onClickLast(param1:MouseEvent) : void
      {
         if(this.currentPage == this.getTotalPage)
         {
            return;
         }
         this.setCurrentPage(this.getTotalPage);
      }
      
      private function onJumpPageClick(param1:MouseEvent) : void
      {
         this.setCurrentPage(this.currentPage);
      }
      
      public function getCurrentPageData() : Array
      {
         var _loc1_:* = this.pageDatas[this.currentPage];
         return _loc1_ != undefined ? _loc1_ : null;
      }
      
      public function setCurrentPage(param1:int) : void
      {
         if(param1 <= 0 || param1 > this.getTotalPage)
         {
            return;
         }
         this.currentPage = param1;
         this.refreshBtn();
         this.refreshPageText();
         this.dispatchEvent(new PageComponentEvent(PageComponentEvent.ON_PAGE_CHANGE,{}));
      }
      
      public function disposeComponent() : void
      {
         if(this.prevBtn != null)
         {
            this.prevBtn.removeEventListener(MouseEvent.CLICK,this.onClickPrev);
         }
         if(this.nextBtn != null)
         {
            this.nextBtn.removeEventListener(MouseEvent.CLICK,this.onClickNext);
         }
         if(this.lastPageBtn != null)
         {
            this.lastPageBtn.removeEventListener(MouseEvent.CLICK,this.onClickLast);
         }
         if(this.firstPageBtn != null)
         {
            this.firstPageBtn.removeEventListener(MouseEvent.CLICK,this.onClickFirst);
         }
         if(this.pageText != null)
         {
            this.pageText.removeEventListener(Event.CHANGE,this.onChangeText);
            this.pageText.removeEventListener(FocusEvent.FOCUS_IN,this.onFocusInPageText);
         }
         if(this.btnJumpPage != null)
         {
            this.pageText.removeEventListener(Event.CHANGE,this.onChangeText);
            this.pageText.removeEventListener(FocusEvent.FOCUS_IN,this.onFocusInPageText);
            this.btnJumpPage.removeEventListener(MouseEvent.CLICK,this.onJumpPageClick);
         }
         this.pageDatas = null;
         this.pageDataMap = null;
         this.totalPageMap = null;
      }
      
      public function cacheCurrentPageData(param1:Array) : void
      {
         this.pageDatas[this.currentPage] = param1;
      }
      
      public function getCurDataType() : String
      {
         return this.curDataType;
      }
      
      public function changePageDataType(param1:String = "default") : void
      {
         this.curDataType = param1;
         if(this.pageDataMap[param1] == null)
         {
            this.pageDataMap[param1] = new Dictionary(false);
         }
         this.pageDatas = this.pageDataMap[param1];
      }
   }
}

