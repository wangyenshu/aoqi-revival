// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.common.DisplayUtil;
   import mmo.common.unifiedicon.UnifiedIcon;
   import mmo.common.unifiedicon.UnifiedIconParams;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.material.panel.specialcommondata.SummaryCommonData;
   import mmo.material.panel.strategy.NoViewStrategy;
   import mmo.material.panel.strategy.SummaryShowStrategy;
   import mmo.util.component.page.PageComponent;
   import mmo.util.component.page.PageComponentEvent;
   
   public class UnifiedSummaryGetPanel extends MaterialPanelBase
   {
      
      private static const PER_PAGE_MAX_NUM:int = 10;
      
      private static const QUALITY_BACKGROUND_SIZE:Number = 70;
      
      private static const ICON_SIZE:Number = 60;
      
      private static const TXT_NUM_FONT_SIZE:int = 14;
      
      private var _pageComponent:PageComponent;
      
      private var _commonData:SummaryCommonData;
      
      private var _spMaterialVec:Vector.<Sprite> = new Vector.<Sprite>();
      
      public function UnifiedSummaryGetPanel()
      {
         super(new NoViewStrategy(),new SummaryShowStrategy());
      }
      
      private static function createIconMask() : Sprite
      {
         var _loc1_:Sprite = new Sprite();
         _loc1_.graphics.beginFill(0);
         _loc1_.graphics.drawRect(0,0,QUALITY_BACKGROUND_SIZE,QUALITY_BACKGROUND_SIZE);
         _loc1_.graphics.endFill();
         return _loc1_;
      }
      
      private static function createTxtNumFormat() : Object
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.RIGHT;
         _loc1_.font = "宋体";
         _loc1_.color = 16777215;
         _loc1_.size = TXT_NUM_FONT_SIZE;
         return {"textFormat":_loc1_};
      }
      
      override protected function getPanelResourceConfig() : Object
      {
         return {
            "f":"material/unifiedsummarygetpanel",
            "c":"mmo.material.panel.UnifiedSummaryGetPanel_Res"
         };
      }
      
      override protected function initPanel() : void
      {
         this._commonData = this.data.commonData as SummaryCommonData;
         this.content.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this.initComponents();
      }
      
      private function initComponents() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Array = null;
         if(this._commonData.data.length > 5)
         {
            _loc1_ = PER_PAGE_MAX_NUM;
            this.content.gotoAndStop(content.totalFrames);
            this._pageComponent = new PageComponent(this._commonData.data,PER_PAGE_MAX_NUM,content["btnPrev"],content["btnNext"],content["txtPage"]);
            this._pageComponent.addEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
            _loc2_ = this._pageComponent.getCurrentPageData();
         }
         else
         {
            _loc1_ = int(this._commonData.data.length);
            this.content.gotoAndStop(this._commonData.data.length);
            _loc2_ = this._commonData.data;
         }
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            this._spMaterialVec.push(content["spMaterial" + _loc3_]);
            _loc3_++;
         }
         this.updatePage(_loc2_);
         this.updateAntiAddictionTips();
      }
      
      private function updatePage(param1:Array) : void
      {
         var _loc3_:Sprite = null;
         var _loc4_:MaterialCommonData = null;
         var _loc5_:UnifiedIconParams = null;
         var _loc6_:UnifiedIcon = null;
         var _loc7_:Sprite = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._spMaterialVec.length)
         {
            _loc3_ = this._spMaterialVec[_loc2_]["container"];
            DisplayUtil.clearContainer(_loc3_,true);
            if(_loc2_ < param1.length)
            {
               _loc3_.visible = true;
               _loc4_ = param1[_loc2_] as MaterialCommonData;
               _loc5_ = new UnifiedIconParams(_loc4_.toString(),true,true,null,false,createTxtNumFormat());
               _loc6_ = new UnifiedIcon(_loc5_);
               _loc6_.setQualityBackground(QUALITY_BACKGROUND_SIZE,ICON_SIZE);
               _loc3_.addChild(_loc6_);
               _loc7_ = createIconMask();
               _loc3_.addChild(_loc7_);
               _loc6_.mask = _loc7_;
            }
            else
            {
               _loc3_.visible = false;
            }
            _loc2_++;
         }
      }
      
      private function updateAntiAddictionTips() : void
      {
         var _loc1_:MovieClip = content["mcAntiAddictinTips"];
         var _loc2_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction);
         if(_loc2_.getAvailableTime() <= 0)
         {
            _loc1_.gotoAndStop(2);
         }
         else if(_loc2_.isOverHalfTime())
         {
            _loc1_.gotoAndStop(1);
         }
         else
         {
            DisplayUtil.stopAndRemove(_loc1_);
         }
      }
      
      private function onPageChange(param1:PageComponentEvent) : void
      {
         this.updatePage(this._pageComponent.getCurrentPageData());
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.content.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         if(this._pageComponent != null)
         {
            this._pageComponent.removeEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
            this._pageComponent.disposeComponent();
            this._pageComponent = null;
         }
      }
   }
}

