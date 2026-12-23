// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.page
{
   import flash.display.DisplayObject;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   
   public class PageComponent extends EventDispatcher
   {
      
      private var pageDatas:PageDatas;
      
      private var prevBtn:DisplayObject;
      
      private var nextBtn:DisplayObject;
      
      private var pageText:TextField;
      
      private var pageTextFormat:String;
      
      private var btnGray:Boolean;
      
      private var firstPageBtn:DisplayObject;
      
      private var lastPageBtn:DisplayObject;
      
      private var currentPage:int;
      
      public function PageComponent(param1:Array, param2:int, param3:DisplayObject, param4:DisplayObject, param5:TextField, param6:DisplayObject = null, param7:DisplayObject = null)
      {
         super();
         this.prevBtn = param3;
         this.nextBtn = param4;
         this.firstPageBtn = param6;
         this.lastPageBtn = param7;
         this.pageText = param5;
         this.pageDatas = new PageDatas(param1,param2);
         this.currentPage = 1;
         this.setPageTextFormat();
         this.setBtnDisableStyle();
         this.initBtn();
      }
      
      public function get getTotalPage() : int
      {
         return this.pageDatas.getTotalPage;
      }
      
      public function get getCurrentPage() : int
      {
         return this.currentPage;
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
      
      public function updateData(param1:Array, param2:Boolean = true, param3:int = -1) : void
      {
         this.pageDatas.updateData(param1,param3);
         if(param2)
         {
            this.currentPage = 1;
         }
         else if(this.currentPage > this.getTotalPage)
         {
            this.currentPage = this.getTotalPage;
         }
         this.refreshPageText();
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
      
      private function refreshBtn() : void
      {
         if(this.btnGray)
         {
            if(this.currentPage <= 1)
            {
               DisplayUtil.applyGray(this.prevBtn);
               if(this.prevBtn is Sprite)
               {
                  Sprite(this.prevBtn).buttonMode = false;
               }
               else if(this.prevBtn is SimpleButton)
               {
                  SimpleButton(this.prevBtn).enabled = false;
               }
               if(this.firstPageBtn != null)
               {
                  DisplayUtil.applyGray(this.firstPageBtn);
                  if(this.firstPageBtn is Sprite)
                  {
                     Sprite(this.firstPageBtn).buttonMode = false;
                  }
                  else if(this.firstPageBtn is SimpleButton)
                  {
                     SimpleButton(this.firstPageBtn).enabled = false;
                  }
               }
            }
            else
            {
               this.prevBtn.filters = [];
               if(this.firstPageBtn != null)
               {
                  this.firstPageBtn.filters = [];
                  if(this.firstPageBtn is Sprite)
                  {
                     Sprite(this.firstPageBtn).buttonMode = true;
                  }
                  else if(this.firstPageBtn is SimpleButton)
                  {
                     SimpleButton(this.firstPageBtn).enabled = true;
                  }
               }
               if(this.prevBtn is Sprite)
               {
                  Sprite(this.prevBtn).buttonMode = true;
               }
               else if(this.prevBtn is SimpleButton)
               {
                  SimpleButton(this.prevBtn).enabled = true;
               }
            }
            if(this.currentPage >= this.getTotalPage)
            {
               DisplayUtil.applyGray(this.nextBtn);
               if(this.nextBtn is Sprite)
               {
                  Sprite(this.nextBtn).buttonMode = false;
               }
               else if(this.nextBtn is SimpleButton)
               {
                  SimpleButton(this.nextBtn).enabled = false;
               }
               if(this.lastPageBtn != null)
               {
                  DisplayUtil.applyGray(this.lastPageBtn);
                  if(this.lastPageBtn is Sprite)
                  {
                     Sprite(this.lastPageBtn).buttonMode = false;
                  }
                  else if(this.lastPageBtn is SimpleButton)
                  {
                     SimpleButton(this.lastPageBtn).enabled = false;
                  }
               }
            }
            else
            {
               this.nextBtn.filters = [];
               if(this.lastPageBtn != null)
               {
                  this.lastPageBtn.filters = [];
                  if(this.lastPageBtn is Sprite)
                  {
                     Sprite(this.lastPageBtn).buttonMode = true;
                  }
                  else if(this.lastPageBtn is SimpleButton)
                  {
                     SimpleButton(this.lastPageBtn).enabled = true;
                  }
               }
               if(this.nextBtn is Sprite)
               {
                  Sprite(this.nextBtn).buttonMode = true;
               }
               else if(this.nextBtn is SimpleButton)
               {
                  SimpleButton(this.nextBtn).enabled = true;
               }
            }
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
      
      public function getCurrentPageData() : Array
      {
         return this.pageDatas.getPageData(this.currentPage);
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
      }
   }
}

