// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): a constant set in the constructor, which the compiler refuses as decompiled.
package mmo.map.search
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.interfaces.IDispose;
   import mmo.loader.LoaderContainer;
   import mmo.region.Translator;
   import mmo.util.component.page.PagingDataCompages;
   import mmo.util.component.tabhost.TabHost;
   
   public class SearchPanelBase extends Sprite implements IDispose
   {
      
      private var START_TIPS_TEXT:String;
      
      private var inputText:TextField;
      
      protected var panel:Sprite;
      
      protected var pagedataComponent:PagingDataCompages;
      
      protected var clickHelper:ClickHelper;
      
      protected var mcSearch:MovieClip;
      
      protected var perPageNum:int;
      
      protected var totalPageNum:int;
      
      protected var onBackPt:Point;
      
      protected var page:MovieClip;
      
      private var tabHost:TabHost;
      
      private var _hadCloseTabPanel:Boolean = true;
      
      private var _hideTabFun:Function;
      
      protected var _setResPacker:SetResPacker;
      
      public function SearchPanelBase(param1:Sprite, param2:int, param3:int, param4:TabHost = null)
      {
         var res:Sprite = param1;
         var perPageNum:int = param2;
         var totalPageNum:int = param3;
         var tabHost:TabHost = param4;
         this.START_TIPS_TEXT = Translator.translate("汉字和拼音都可以搜索哦");
         super();
         this.panel = res;
         this.perPageNum = perPageNum;
         this.totalPageNum = totalPageNum;
         this.tabHost = tabHost;
         this.clickHelper = new ClickHelper(this.panel);
         this.clickHelper.regClickFunc("btnClose",function():void
         {
            hide(false);
         });
         this._setResPacker = new SetResPacker(this.panel);
         this.initComponent();
         this.initPagingDataCompages();
         this.initListener();
      }
      
      private function initPagingDataCompages() : void
      {
         this.pagedataComponent = new PagingDataCompages(this.page,this.perPageNum,this.totalPageNum);
         this.pagedataComponent.addGetPageDataByServerFunc(this.getData);
         this.pagedataComponent.updateCurPageCommponents();
      }
      
      protected function initComponent() : void
      {
         this.page = this.panel["page"];
         this.mcSearch = this.panel["mcSearch"];
         this.mcSearch.gotoAndStop(1);
         this.inputText = this.panel.getChildByName("inputText") as TextField;
         this.inputText.text = this.START_TIPS_TEXT;
      }
      
      protected function getData(param1:Function) : void
      {
      }
      
      protected function initListener() : void
      {
         this.inputText.addEventListener(Event.CHANGE,this.onInputChange);
         this.inputText.addEventListener(FocusEvent.FOCUS_OUT,this.onFocusOut);
         this.inputText.addEventListener(FocusEvent.FOCUS_IN,this.onFocusIn);
         this.clickHelper.regClickFunc("btnSearch",this.onSearch);
         this.clickHelper.regClickFunc("btnReset",this.onReset);
      }
      
      protected function onReset() : void
      {
         this.mcSearch.gotoAndStop(1);
         this.inputText.text = this.START_TIPS_TEXT;
         LoaderContainer.instance.stage.focus = null;
      }
      
      protected function onSearch() : void
      {
         var _loc1_:String = this.inputText.text;
         if(_loc1_ == this.START_TIPS_TEXT || _loc1_ == "")
         {
            LoaderContainer.instance.stage.focus = null;
            return;
         }
         this.search(_loc1_);
      }
      
      protected function onInputChange(param1:Event) : void
      {
         var _loc2_:* = this.inputText.text;
         if(_loc2_ == this.START_TIPS_TEXT)
         {
            return;
         }
         this.search(_loc2_);
      }
      
      protected function search(param1:*) : void
      {
      }
      
      private function onFocusIn(param1:FocusEvent) : void
      {
         if(this.inputText.text == this.START_TIPS_TEXT)
         {
            this.inputText.text = "";
         }
      }
      
      private function onFocusOut(param1:FocusEvent) : void
      {
         if(this.inputText.text == "")
         {
            this.inputText.text = this.START_TIPS_TEXT;
         }
      }
      
      public function show() : void
      {
         this.panel.visible = true;
         this._hadCloseTabPanel = false;
      }
      
      public function hide(param1:Boolean = true) : void
      {
         this.onBackPt = new Point(this.panel.x,this.panel.y);
         if(param1)
         {
            this.onHide();
         }
         else
         {
            TweenLite.to(this.panel,0.15,{
               "x":939,
               "ease":Linear.easeIn,
               "onComplete":this.onHide
            });
            this.tabHost.resetTabs();
            this._hadCloseTabPanel = true;
            if(this._hideTabFun != null)
            {
               this._hideTabFun.apply();
            }
         }
      }
      
      private function onHide() : void
      {
         this.panel.visible = false;
         this.panel.x = this.onBackPt.x;
         this.panel.y = this.onBackPt.y;
      }
      
      public function get hadCloseTabPanel() : Boolean
      {
         return this._hadCloseTabPanel;
      }
      
      public function dispose() : void
      {
         this._hadCloseTabPanel = true;
         if(this.pagedataComponent != null)
         {
            this.pagedataComponent.dispose();
         }
         if(this.inputText != null)
         {
            this.inputText.removeEventListener(Event.CHANGE,this.onInputChange);
            this.inputText.removeEventListener(FocusEvent.FOCUS_OUT,this.onFocusOut);
            this.inputText.removeEventListener(FocusEvent.FOCUS_IN,this.onFocusIn);
         }
      }
      
      public function get hideTabFun() : Function
      {
         return this._hideTabFun;
      }
      
      public function set hideTabFun(param1:Function) : void
      {
         this._hideTabFun = param1;
      }
   }
}

