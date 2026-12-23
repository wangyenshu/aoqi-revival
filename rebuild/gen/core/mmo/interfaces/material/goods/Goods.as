// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.goods
{
   import com.adobe.utils.StringUtil;
   
   public class Goods
   {
      
      private var _type:int;
      
      private var _materialId:int;
      
      private var _displayPrice:int;
      
      private var _commonPrice:int;
      
      private var _vipPrice:int;
      
      private var _displayRMB:int;
      
      private var _commonRMB:int;
      
      private var _vipRMB:int;
      
      private var _limits:String;
      
      private var _canBuyInMall:Boolean;
      
      private var _priority:int;
      
      private var _isOnline:Boolean;
      
      private var _rmbCategory:String;
      
      public function Goods(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:String, param10:int, param11:int, param12:int, param13:String)
      {
         super();
         this._type = param1;
         this._materialId = param2;
         this._displayPrice = param3;
         this._commonPrice = param4;
         this._vipPrice = param5;
         this._displayRMB = param6;
         this._commonRMB = param7;
         this._vipRMB = param8;
         this._limits = param9;
         this._canBuyInMall = param10 == 1;
         this._priority = param11;
         this._isOnline = param12 == 1;
         this._rmbCategory = param13;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get materialId() : int
      {
         return this._materialId;
      }
      
      public function get displayPrice() : int
      {
         return this._displayPrice;
      }
      
      public function get commonPrice() : int
      {
         return this._commonPrice;
      }
      
      public function get vipPrice() : int
      {
         return this._vipPrice;
      }
      
      public function get displayRMB() : int
      {
         return this._displayRMB;
      }
      
      public function get commonRMB() : int
      {
         return this._commonRMB;
      }
      
      public function get vipRMB() : int
      {
         return this._vipRMB;
      }
      
      public function get limits() : String
      {
         return this._limits;
      }
      
      public function get canBuyInMall() : Boolean
      {
         return this._canBuyInMall;
      }
      
      public function get priority() : int
      {
         return this._priority;
      }
      
      public function get vipLimit() : int
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         if(this._limits == "" || this._limits == null)
         {
            return 0;
         }
         var _loc1_:Array = this._limits.split("#");
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = _loc2_.split(":");
            if(_loc3_[0] == "1")
            {
               return int(_loc3_[1]);
            }
         }
         return 0;
      }
      
      public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
      
      public function get rmbCategory() : String
      {
         return StringUtil.trim(this._rmbCategory);
      }
   }
}

