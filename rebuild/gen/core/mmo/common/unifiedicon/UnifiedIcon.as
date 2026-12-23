// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.unifiedicon
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialQuality;
   import mmo.interfaces.material.MaterialTypes;
   
   public class UnifiedIcon extends Sprite
   {
      
      private static const QUALITY_BACKGROUND_RES_SIZE:Number = 80;
      
      private static const DEFAULT_QUALITY_CONTENT_SCALE:Number = 0.85;
      
      private var _type:int;
      
      private var _view:Sprite;
      
      private var _childrenIcon:Vector.<Sprite>;
      
      private var _params:UnifiedIconParams;
      
      private var _background:Sprite;
      
      private var _normalSize:Number = UnifiedIconLoader.NORMAL_ICON_SIZE;
      
      private var _usingQualityBackground:Boolean;
      
      private var _viewX:Number;
      
      private var _viewY:Number;
      
      private var _viewScaleX:Number;
      
      private var _viewScaleY:Number;
      
      public function UnifiedIcon(param1:*, param2:Boolean = true, param3:Boolean = true, param4:ApplicationDomain = null, param5:* = false)
      {
         super();
         if(param1 is UnifiedIconParams)
         {
            this._params = param1;
         }
         else
         {
            this._params = new UnifiedIconParams(param1,param2,param3,param4,param5);
         }
         this.setIconType();
         this.setIconView();
         this.saveViewLayout();
         this._params.withTips && this.setMaterialIconTips();
         this._params.withTxtNum && this.addTxtNumToIcon();
         this._params.withBackground && this.setBackground();
      }
      
      public function get asCom() : GComponent
      {
         return new GComponent(this);
      }
      
      public function get displayObject() : Sprite
      {
         return this;
      }
      
      public function setSize(param1:Number) : UnifiedIcon
      {
         if(this._usingQualityBackground)
         {
            return this;
         }
         this._normalSize = param1;
         scaleX = scaleY = param1 / UnifiedIconLoader.NORMAL_ICON_SIZE;
         return this;
      }
      
      private function setIconType() : void
      {
         this._type = 2;
         if(this._params.info.indexOf(":") == -1 || this._params.info.indexOf("$") != -1)
         {
            this._type = 1;
         }
         else if(this._params.info.indexOf(":") != -1)
         {
            this._type = 0;
         }
      }
      
      public function get info() : String
      {
         return this._params.info;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get numChildrenIcon() : int
      {
         return this._childrenIcon.length;
      }
      
      private function getChildIconSize() : Number
      {
         return UnifiedIconLoader.NORMAL_ICON_SIZE * this._childrenIcon[0].scaleX;
      }
      
      public function replaceChildIcon(param1:int, param2:Sprite) : void
      {
         param2.x = this._childrenIcon[param1].x;
         param2.y = this._childrenIcon[param1].y;
         this._view.removeChildAt(param1);
         this._view.addChild(param2);
         this._view.setChildIndex(param2,param1);
         this._childrenIcon[param1] = param2;
      }
      
      private function setIconView() : void
      {
         var infos:Array = null;
         var childIcon:Sprite = null;
         this._childrenIcon = new Vector.<Sprite>(0);
         if(this._params.viewGenerator != null)
         {
            this._view = this._params.viewGenerator(this);
            if(this._view != null)
            {
               addChild(this._view);
               this._childrenIcon.push(this._view);
               return;
            }
         }
         switch(this._type)
         {
            case 0:
               infos = this._params.info.split("#");
               UnifiedIconHelper.orderErgodic(infos,function(param1:String, param2:int, param3:Array):void
               {
                  childIcon = new UnifiedChildIcon(param1,_params.domain);
                  _childrenIcon.push(childIcon);
               });
               this._view = UnifiedIconHelper.mergeIconSquare(this._childrenIcon,UnifiedIconLoader.NORMAL_ICON_SIZE,this._params.childrenLeading);
               break;
            case 1:
               this._view = UnifiedIconLoader.getStrengthenComboIcon(this._params.info);
               this._childrenIcon.push(this._view);
         }
         this._view && addChild(this._view);
      }
      
      private function saveViewLayout() : void
      {
         if(this._view == null)
         {
            return;
         }
         this._viewX = this._view.x;
         this._viewY = this._view.y;
         this._viewScaleX = this._view.scaleX;
         this._viewScaleY = this._view.scaleY;
      }
      
      private function restoreViewLayout() : void
      {
         if(this._view == null)
         {
            return;
         }
         this._view.x = this._viewX;
         this._view.y = this._viewY;
         this._view.scaleX = this._viewScaleX;
         this._view.scaleY = this._viewScaleY;
      }
      
      private function setMaterialIconTips() : void
      {
         if(this._params.addIconTips != null && Boolean(this._params.addIconTips(this)))
         {
            return;
         }
         var _loc1_:Array = this._params.info.split("#");
         var _loc2_:int = _loc1_.length - 1;
         while(_loc2_ >= 0)
         {
            if(!(this._params.addChildIconTips != null && Boolean(this._params.addChildIconTips(this._childrenIcon[_loc2_],_loc1_[_loc2_]))))
            {
               if(this._type == 0)
               {
                  UnifiedIconLoader.setSingleMaterialIconTips(this._childrenIcon[_loc2_],_loc1_[_loc2_],this._params.domain);
               }
            }
            _loc2_--;
         }
      }
      
      public function setBackground(param1:Sprite = null) : void
      {
         this._usingQualityBackground = false;
         scaleX = scaleY = this._normalSize / UnifiedIconLoader.NORMAL_ICON_SIZE;
         this.clearChildQualityBackgrounds();
         this.restoreViewLayout();
         this.setBackgroundView(param1);
      }
      
      private function setBackgroundView(param1:Sprite = null) : void
      {
         this._background && removeChild(this._background);
         if(!param1 && this._params.backgroundGenerator != null)
         {
            param1 = this._params.backgroundGenerator(this);
         }
         if(!param1)
         {
            param1 = UnifiedIconHelper.getDefaultBackground(this._params.domain);
         }
         this._background = param1;
         addChild(this._background);
         setChildIndex(this._background,0);
      }
      
      public function setQualityBackground(param1:Number = 80, param2:Number = -1) : UnifiedIcon
      {
         var _loc5_:Array = null;
         var _loc6_:Number = NaN;
         var _loc7_:int = 0;
         if(param1 <= 0)
         {
            param1 = QUALITY_BACKGROUND_RES_SIZE;
         }
         if(param2 <= 0)
         {
            param2 = param1 * DEFAULT_QUALITY_CONTENT_SCALE;
         }
         this._usingQualityBackground = true;
         scaleX = scaleY = 1;
         var _loc3_:ApplicationDomain = this._params.domain == null ? ApplicationDomain.currentDomain : this._params.domain;
         var _loc4_:IMaterialFactory = ServiceContainer.getService(IMaterialFactory) as IMaterialFactory;
         if(this._type == 0 && this._childrenIcon.length > 1)
         {
            this.clearBackgroundView();
            this.restoreViewLayout();
            _loc5_ = this._params.info.split("#");
            _loc6_ = param2 / param1;
            _loc7_ = 0;
            while(_loc7_ < this._childrenIcon.length)
            {
               if(this._childrenIcon[_loc7_] is UnifiedChildIcon)
               {
                  UnifiedChildIcon(this._childrenIcon[_loc7_]).setQualityBackground(this.getMaterialQuality(_loc5_[_loc7_],_loc4_),_loc6_,_loc3_);
               }
               _loc7_++;
            }
            this._view.scaleX = this._viewScaleX * param1 / UnifiedIconLoader.NORMAL_ICON_SIZE;
            this._view.scaleY = this._viewScaleY * param1 / UnifiedIconLoader.NORMAL_ICON_SIZE;
            return this;
         }
         this.clearChildQualityBackgrounds();
         this.setBackgroundView(UnifiedIconHelper.getQualityBackground(this.getMaterialQuality(this._params.info,_loc4_),_loc3_));
         this._background.scaleX = this._background.scaleY = param1 / QUALITY_BACKGROUND_RES_SIZE;
         if(this._view != null)
         {
            this._view.scaleX = this._viewScaleX * param2 / UnifiedIconLoader.NORMAL_ICON_SIZE;
            this._view.scaleY = this._viewScaleY * param2 / UnifiedIconLoader.NORMAL_ICON_SIZE;
            this._view.x = this._viewX + (param1 - param2) / 2;
            this._view.y = this._viewY + (param1 - param2) / 2;
         }
         return this;
      }
      
      private function clearBackgroundView() : void
      {
         if(this._background != null)
         {
            removeChild(this._background);
            this._background = null;
         }
      }
      
      private function clearChildQualityBackgrounds() : void
      {
         var _loc1_:Sprite = null;
         if(this._type != 0)
         {
            return;
         }
         for each(_loc1_ in this._childrenIcon)
         {
            if(_loc1_ is UnifiedChildIcon)
            {
               UnifiedChildIcon(_loc1_).clearQualityBackground();
            }
         }
      }
      
      private function getMaterialQuality(param1:String, param2:IMaterialFactory) : MaterialQuality
      {
         if(this._type != 0)
         {
            return MaterialQuality.getLowestQuality();
         }
         var _loc3_:Object = UnifiedIconHelper.parseMaterialCommonData(param1);
         if(_loc3_["type"] == MaterialTypes.TYPE_PET)
         {
            return MaterialQuality.getTransparentQuality();
         }
         if(param2 == null)
         {
            return MaterialQuality.getLowestQuality();
         }
         var _loc4_:IMaterialService = param2.getService(_loc3_["type"]);
         if(_loc4_ == null)
         {
            return MaterialQuality.getLowestQuality();
         }
         var _loc5_:Material = _loc4_.getMaterialById(_loc3_["id"]);
         return _loc5_ == null ? MaterialQuality.getLowestQuality() : _loc5_.getQualityByQuantity(_loc3_["num"]);
      }
      
      protected function addTxtNumToIcon() : void
      {
         if(this._type !== 0)
         {
            return;
         }
         UnifiedIconHelper.orderErgodic(this._childrenIcon,function(param1:UnifiedChildIcon, param2:int, param3:*):void
         {
            param1.addTxtNumToIcon(_params.txtNumFormat);
         });
      }
   }
}

