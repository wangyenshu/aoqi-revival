// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.unifiedicon
{
   import flash.system.ApplicationDomain;
   
   public class UnifiedIconParams
   {
      
      private var _info:String;
      
      private var _withTips:Boolean;
      
      private var _withTxtNum:Boolean;
      
      private var _domain:ApplicationDomain;
      
      private var _withBackground:Boolean;
      
      private var _txtNumFormat:Object;
      
      private var _viewGenerator:Function;
      
      private var _backgroundGenerator:Function;
      
      private var _addIconTips:Function;
      
      private var _addChildIconTips:Function;
      
      private var _childrenLeading:Number;
      
      public function UnifiedIconParams(param1:String, param2:Boolean = true, param3:Boolean = true, param4:ApplicationDomain = null, param5:* = false, param6:Object = null, param7:Function = null, param8:Function = null, param9:Function = null, param10:Function = null, param11:Number = 0)
      {
         super();
         this._info = fixInfo(param1);
         this._withTips = param2;
         this._withTxtNum = param3;
         this._domain = param4;
         this._withBackground = param5;
         this._txtNumFormat = param6;
         this._viewGenerator = param7;
         this._backgroundGenerator = param8;
         this._addIconTips = param9;
         this._addChildIconTips = param10;
         this._childrenLeading = param11;
      }
      
      private static function fixInfo(param1:String) : String
      {
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         if(param1.indexOf("104:1") == 0)
         {
            return param1.replace("104:1","8:26");
         }
         if(param1.indexOf("105:1") == 0)
         {
            return param1.replace("105:1","8:25");
         }
         if(param1.indexOf("#") < 0)
         {
            return param1;
         }
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:Array = param1.split("#");
         _loc6_ = 0;
         while(_loc6_ < _loc4_.length)
         {
            _loc5_ = _loc4_[_loc6_];
            _loc7_ = _loc2_.indexOf(_loc5_);
            if(_loc7_ < 0)
            {
               _loc2_.push(_loc5_);
               _loc3_.push(1);
            }
            else
            {
               _loc3_[_loc7_] += 1;
            }
            _loc6_++;
         }
         _loc6_ = 0;
         while(_loc6_ < _loc2_.length)
         {
            _loc8_ = int(_loc3_[_loc6_]);
            if(_loc8_ > 1)
            {
               _loc2_[_loc6_] = _loc2_[_loc6_] + ":" + _loc8_;
            }
            _loc6_++;
         }
         return _loc2_.join("#");
      }
      
      public static function createFromObj(param1:Object) : UnifiedIconParams
      {
         var _loc2_:UnifiedIconParams = new UnifiedIconParams("");
         _loc2_._info = fixInfo(UnifiedIconHelper.getValue(param1,["info"]));
         _loc2_._withTips = UnifiedIconHelper.getValue(param1,["withTips","tips"],true);
         _loc2_._withTxtNum = UnifiedIconHelper.getValue(param1,["withTxtNum","withNum"],true);
         _loc2_._withBackground = UnifiedIconHelper.getValue(param1,["withBackground","withBg"],false);
         _loc2_._txtNumFormat = UnifiedIconHelper.getValue(param1,["txtNumFormat","txtFormat","textFormat"]);
         _loc2_._viewGenerator = UnifiedIconHelper.getValue(param1,["viewGenerator"]);
         _loc2_._backgroundGenerator = UnifiedIconHelper.getValue(param1,["backgroundGenerator"]);
         _loc2_._addIconTips = UnifiedIconHelper.getValue(param1,["addIconTips"]);
         _loc2_._addChildIconTips = UnifiedIconHelper.getValue(param1,["addChildIconTips"]);
         _loc2_._childrenLeading = UnifiedIconHelper.getValue(param1,["childrenLeading"],0);
         return _loc2_;
      }
      
      public function get info() : String
      {
         return this._info;
      }
      
      public function get withTips() : Boolean
      {
         return this._withTips;
      }
      
      public function get withBackground() : Boolean
      {
         return this._withBackground;
      }
      
      public function get withTxtNum() : Boolean
      {
         return this._withTxtNum;
      }
      
      public function get domain() : ApplicationDomain
      {
         return this._domain;
      }
      
      public function get txtNumFormat() : Object
      {
         return this._txtNumFormat;
      }
      
      public function get viewGenerator() : Function
      {
         return this._viewGenerator;
      }
      
      public function get backgroundGenerator() : Function
      {
         return this._backgroundGenerator;
      }
      
      public function get addIconTips() : Function
      {
         return this._addIconTips;
      }
      
      public function get addChildIconTips() : Function
      {
         return this._addChildIconTips;
      }
      
      public function get childrenLeading() : Number
      {
         return this._childrenLeading;
      }
   }
}

