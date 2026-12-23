// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.unifiedicon
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.material.MaterialQuality;
   import mmo.interfaces.material.MaterialTypes;
   
   internal class UnifiedChildIcon extends Sprite
   {
      
      private static const QUALITY_BACKGROUND_RES_SIZE:Number = 80;
      
      private var _info:String;
      
      private var _domain:ApplicationDomain;
      
      private var _txtLayer:Sprite;
      
      private var _icon:Sprite;
      
      private var _qualityBackground:Sprite;
      
      public function UnifiedChildIcon(param1:String, param2:ApplicationDomain)
      {
         super();
         this._info = param1;
         this._domain = param2;
         this._icon = UnifiedIconLoader.getSingleMaterialIcon(this._info,this._domain);
         this._txtLayer = new Sprite();
         this._txtLayer.name = "txtLayer";
         this._txtLayer.mouseChildren = this._txtLayer.mouseEnabled = false;
         addChildAt(this._icon,numChildren);
         addChildAt(this._txtLayer,numChildren);
      }
      
      public function setQualityBackground(param1:MaterialQuality, param2:Number, param3:ApplicationDomain) : void
      {
         this.clearQualityBackground();
         this._qualityBackground = UnifiedIconHelper.getQualityBackground(param1,param3);
         this._qualityBackground.scaleX = this._qualityBackground.scaleY = UnifiedIconLoader.NORMAL_ICON_SIZE / QUALITY_BACKGROUND_RES_SIZE;
         addChildAt(this._qualityBackground,0);
         var _loc4_:Number = UnifiedIconLoader.NORMAL_ICON_SIZE * (1 - param2) / 2;
         this._icon.scaleX = this._icon.scaleY = param2;
         this._icon.x = this._icon.y = _loc4_;
         this._txtLayer.scaleX = this._txtLayer.scaleY = param2;
         this._txtLayer.x = this._txtLayer.y = _loc4_;
      }
      
      public function clearQualityBackground() : void
      {
         if(this._qualityBackground != null)
         {
            removeChild(this._qualityBackground);
            this._qualityBackground = null;
         }
         this._icon.x = this._icon.y = 0;
         this._icon.scaleX = this._icon.scaleY = 1;
         this._txtLayer.x = this._txtLayer.y = 0;
         this._txtLayer.scaleX = this._txtLayer.scaleY = 1;
      }
      
      public function addTxtNumToIcon(param1:Object = null) : void
      {
         var _loc2_:TextField = null;
         var _loc3_:Object = UnifiedIconHelper.parseMaterialCommonData(this._info);
         if(_loc3_["type"] == MaterialTypes.TYPE_PET || _loc3_["type"] == MaterialTypes.CHAT_BUBBLE || _loc3_["type"] == MaterialTypes.CHAT_EMOJI || _loc3_["type"] == UnifiedIconLoader.ICON_TYPE_SUIT || _loc3_["type"] == UnifiedIconLoader.ICON_TYPE_MultiClothes || _loc3_["num"] == -1)
         {
            return;
         }
         _loc2_ = this._txtLayer.getChildByName("txtNum") as TextField;
         if(Boolean(_loc2_))
         {
            this._txtLayer.removeChild(_loc2_);
         }
         _loc2_ = new TextField();
         _loc2_.name = "txtNum";
         var _loc4_:Number = Number(_loc3_["num"]);
         if(_loc4_ % 1000 > 0)
         {
            _loc2_.text = "x" + _loc4_;
         }
         else
         {
            _loc2_.text = "x" + ActUtil.fixNumberUnitString(_loc4_);
         }
         this._txtLayer.addChild(_loc2_);
         this.setTxtNumFormat(param1);
      }
      
      private function setTxtNumFormat(param1:Object) : void
      {
         var _loc2_:TextFormat = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc3_:Array = null;
         var _loc6_:TextField = this._txtLayer.getChildByName("txtNum") as TextField;
         if(null == param1)
         {
            _loc2_ = UnifiedIconHelper.getDefaultTxtNumFormat();
            _loc3_ = UnifiedIconHelper.getDefaultTxtNumFilters();
         }
         else if(param1 is TextFormat)
         {
            _loc2_ = param1 as TextFormat;
         }
         else
         {
            _loc2_ = UnifiedIconHelper.getValue(param1,["textFormat"],UnifiedIconHelper.getDefaultTxtNumFormat());
            _loc3_ = UnifiedIconHelper.getValue(param1,["filters"],UnifiedIconHelper.getDefaultTxtNumFilters());
         }
         _loc4_ = UnifiedIconHelper.getValue(param1,["dx"],0);
         _loc5_ = UnifiedIconHelper.getValue(param1,["dy"],0);
         _loc6_.setTextFormat(_loc2_);
         _loc6_.width = Math.max(UnifiedIconLoader.NORMAL_ICON_SIZE,(_loc6_.text.length + 1) * int(_loc2_.size) * 0.6);
         _loc6_.height = Math.max(int(_loc2_.size) * 1.2,Math.ceil(_loc6_.textHeight) + 4);
         _loc6_.x = (UnifiedIconLoader.NORMAL_ICON_SIZE - _loc6_.width) / 2 + _loc4_;
         _loc6_.y = UnifiedIconLoader.NORMAL_ICON_SIZE - int(_loc2_.size) + _loc5_;
         _loc6_.filters = _loc3_;
      }
   }
}

