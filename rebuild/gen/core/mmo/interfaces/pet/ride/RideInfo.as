// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.ride
{
   import com.adobe.utils.StringUtil;
   
   public class RideInfo
   {
      
      private var _petId:int;
      
      private var _name:String;
      
      private var _flyType:int;
      
      private var _teamType:int;
      
      private var _rideCardArr:Array;
      
      private var _rideBuffId:int;
      
      private var _rideBuffDes:String;
      
      private var _walkSpeedScale:int;
      
      private var _clothesId:int;
      
      private var _validateConditions:String;
      
      private var _isV2:Boolean;
      
      private var _hasMoveEffect:Boolean;
      
      public function RideInfo(param1:int, param2:String, param3:int, param4:int, param5:String, param6:int, param7:String, param8:int, param9:int, param10:* = "", param11:Boolean = false, param12:Boolean = false)
      {
         var _loc13_:int = 0;
         super();
         this._petId = param1;
         this._name = param2;
         this._flyType = param3;
         this._teamType = param4;
         this._rideCardArr = StringUtil.split2IntegerArray(param5,",");
         this._rideBuffId = param6;
         this._rideBuffDes = param7;
         this._walkSpeedScale = param8;
         this._clothesId = param9;
         this._validateConditions = param10;
         if(this._rideCardArr.length > 0)
         {
            if(this._validateConditions != "")
            {
               this._validateConditions += ";";
            }
            this._validateConditions += "2@15:";
            this._validateConditions += this._rideCardArr[0];
            _loc13_ = 1;
            while(_loc13_ < this._rideCardArr.length)
            {
               this._validateConditions += "|15:";
               this._validateConditions += this._rideCardArr[_loc13_];
               _loc13_++;
            }
         }
         this._isV2 = param11;
         this._hasMoveEffect = param12;
      }
      
      public function get petId() : int
      {
         return this._petId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get flyType() : int
      {
         return this._flyType;
      }
      
      public function get teamType() : int
      {
         return this._teamType;
      }
      
      public function get rideCardArr() : Array
      {
         return this._rideCardArr;
      }
      
      public function get rideBuffId() : int
      {
         return this._rideBuffId;
      }
      
      public function get rideBuffDes() : String
      {
         return this._rideBuffDes;
      }
      
      public function get walkSpeedScale() : int
      {
         return this._walkSpeedScale;
      }
      
      public function get clothesId() : int
      {
         return this._clothesId;
      }
      
      public function get validateConditions() : String
      {
         return this._validateConditions;
      }
      
      public function get isV2() : Boolean
      {
         return this._isV2;
      }
      
      public function get hasMoveEffect() : Boolean
      {
         return this._hasMoveEffect;
      }
   }
}

