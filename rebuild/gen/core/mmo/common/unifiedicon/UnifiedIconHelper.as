// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.unifiedicon
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.system.ApplicationDomain;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.material.MaterialQuality;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   
   public class UnifiedIconHelper
   {
      
      public function UnifiedIconHelper()
      {
         super();
      }
      
      public static function getValue(param1:Object, param2:Array, param3:* = null) : *
      {
         var _loc4_:String = null;
         if(param1 != null)
         {
            for each(_loc4_ in param2)
            {
               if(param1.hasOwnProperty(_loc4_))
               {
                  return param1[_loc4_];
               }
            }
         }
         return param3;
      }
      
      public static function getDefaultTxtNumFilters() : Array
      {
         return [new GlowFilter(39321)];
      }
      
      public static function getDefaultTxtNumFormat() : TextFormat
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.RIGHT;
         _loc1_.font = "宋体";
         _loc1_.color = 16777215;
         _loc1_.size = 20;
         return _loc1_;
      }
      
      internal static function getDefaultBackground(param1:ApplicationDomain, param2:Boolean = true) : Sprite
      {
         var bgLayer:Sprite = null;
         var domain:ApplicationDomain = param1;
         var lock:Boolean = param2;
         bgLayer = new Sprite();
         LoadResUtil.loadRes("library_res/unifiedicon/unifiedicon_res","mmo.common.unifiedicon.Background",function(param1:Sprite):void
         {
            bgLayer.addChild(param1);
         },domain,lock);
         return bgLayer;
      }
      
      internal static function getQualityBackground(param1:MaterialQuality, param2:ApplicationDomain, param3:Boolean = true) : Sprite
      {
         var bgLayer:Sprite = null;
         var quality:MaterialQuality = param1;
         var domain:ApplicationDomain = param2;
         var lock:Boolean = param3;
         bgLayer = new Sprite();
         LoadResUtil.loadRes("library_res/unifiedicon/unifiedicon_res","mmo.common.unifiedicon.BackgroundQualities",function(param1:Sprite):void
         {
            MovieClip(param1).gotoAndStop(quality.frame);
            bgLayer.addChild(param1);
         },domain,lock);
         return bgLayer;
      }
      
      internal static function getMagnifier(param1:ApplicationDomain, param2:Function, param3:Boolean = true) : void
      {
         var domain:ApplicationDomain = param1;
         var callback:Function = param2;
         var lock:Boolean = param3;
         LoadResUtil.loadRes("library_res/unifiedicon/unifiedicon_res","mmo.common.unifiedicon.Magnifier",function(param1:Sprite):void
         {
            InteractUtil.applyCallback(callback,[param1]);
         },domain,lock);
      }
      
      public static function mergeIconSquare(param1:Vector.<Sprite>, param2:Number, param3:Number = 0) : Sprite
      {
         var _loc5_:Sprite = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc4_:Sprite = new Sprite();
         var _loc6_:int = int(param1.length);
         var _loc10_:int = Math.ceil(Math.sqrt(_loc6_));
         var _loc11_:int = Math.ceil(_loc6_ / _loc10_);
         var _loc12_:Number = (_loc10_ - _loc6_ % _loc10_) % _loc10_ * param2 / 2;
         var _loc13_:Number = (_loc10_ - _loc11_) * (param2 + param3) / 2;
         _loc7_ = 0;
         while(_loc7_ < _loc6_)
         {
            _loc8_ = Math.floor(_loc7_ / _loc10_);
            _loc9_ = _loc7_ % _loc10_;
            _loc5_ = param1[_loc7_];
            _loc5_.x = _loc7_ % _loc10_ * param2 + (_loc8_ == _loc11_ - 1 ? _loc12_ : 0) + (_loc9_ == 0 ? 0 : param3);
            _loc5_.y = _loc8_ * param2 + _loc13_ + (_loc8_ == 0 ? 0 : param3);
            _loc4_.addChild(_loc5_);
            _loc7_++;
         }
         _loc4_.scaleX = _loc4_.scaleY = param2 / (param2 + (_loc10_ - 1) * (param2 + param3));
         return _loc4_;
      }
      
      public static function orderErgodic(param1:*, param2:Function) : void
      {
         var _loc3_:int = 0;
         if(!param1 || param1.length == 0)
         {
            return;
         }
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            param2(param1[_loc3_],_loc3_,param1);
            _loc3_++;
         }
      }
      
      public static function createButton(param1:Number = 60, param2:Number = 60) : SimpleButton
      {
         var _loc3_:SimpleButton = new SimpleButton();
         var _loc4_:Sprite = new Sprite();
         _loc4_.graphics.beginFill(0,0);
         _loc4_.graphics.drawRect(0,0,param1,param2);
         _loc4_.graphics.endFill();
         _loc3_.upState = _loc3_.downState = _loc3_.overState = _loc3_.hitTestState = _loc4_;
         return _loc3_;
      }
      
      public static function parseMaterialCommonData(param1:String) : Object
      {
         var type:int = 0;
         var id:int = 0;
         var num:int = 0;
         var level:int = 0;
         var e4pSvc:IEquipment4PetService = null;
         var info:String = param1;
         var data:Array = info.split(":").map(function(... rest):int
         {
            return parseInt(rest[0]);
         });
         type = int(data[0]);
         id = int(data[1]);
         if(type == MaterialTypes.TYPE_PET || type == MaterialTypes.LEGEND_STONE || type == MaterialTypes.TYPE_STARGOD || type == MaterialTypes.RIDE_PET_CARD)
         {
            level = int(data[2]);
            num = int(data[3]);
         }
         else if(type == MaterialTypes.EQUIPMENT4PET_ITEM)
         {
            e4pSvc = forSvc(IEquipment4PetService);
            if(!e4pSvc.getEquipmentInfoByDefineId(id).canEquip && data.length == 3)
            {
               num = int(data[2]);
            }
            else
            {
               level = int(data[2]);
               num = int(data[3]);
            }
         }
         else
         {
            num = int(data[2]);
         }
         level ||= 1;
         num ||= 1;
         return {
            "type":type,
            "id":id,
            "level":level,
            "num":num
         };
      }
   }
}

