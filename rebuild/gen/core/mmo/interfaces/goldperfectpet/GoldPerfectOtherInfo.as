// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldperfectpet
{
   import com.adobe.utils.StringUtil;
   
   public class GoldPerfectOtherInfo
   {
      
      private var _commendStargod:Array;
      
      private var _commendStudy:Array;
      
      private var _commendGuardStoneId:int;
      
      private var _commendEquipment:Array;
      
      public function GoldPerfectOtherInfo(param1:Array, param2:Array, param3:String, param4:String)
      {
         var _loc5_:String = null;
         super();
         this._commendEquipment = [];
         if(StringUtil.isNullOrEmpty(param4) == false)
         {
            this._commendEquipment = param4.split(",");
         }
         this._commendStargod = new Array();
         var _loc6_:int = 0;
         while(_loc6_ < param1.length)
         {
            _loc5_ = param1[_loc6_];
            if(_loc5_ != "")
            {
               this._commendStargod.push(parseInt(_loc5_));
            }
            _loc6_++;
         }
         this._commendStudy = new Array();
         _loc6_ = 0;
         while(_loc6_ < param2.length)
         {
            _loc5_ = param2[_loc6_];
            if(_loc5_ == "")
            {
               break;
            }
            this._commendStudy.push(parseInt(_loc5_));
            _loc6_++;
         }
         if(param3 == "")
         {
            this._commendGuardStoneId = 0;
         }
         else
         {
            this._commendGuardStoneId = parseInt(param3);
         }
      }
      
      public function copy() : GoldPerfectOtherInfo
      {
         var _loc1_:Array = this._commendStargod.concat();
         var _loc2_:Array = this._commendStudy.concat();
         return new GoldPerfectOtherInfo(_loc1_,_loc2_,this._commendGuardStoneId.toString(),this._commendEquipment.join(","));
      }
      
      public function set commendStargod(param1:Array) : void
      {
         this._commendStargod = param1;
      }
      
      public function get commendStargod() : Array
      {
         return this._commendStargod;
      }
      
      public function set commendStudy(param1:Array) : void
      {
         this._commendStudy = param1;
      }
      
      public function get commendStudy() : Array
      {
         return this._commendStudy;
      }
      
      public function set commendGuardStoneId(param1:int) : void
      {
         this._commendGuardStoneId = param1;
      }
      
      public function get commendGuardStoneId() : int
      {
         return this._commendGuardStoneId;
      }
      
      public function get commendEquipment() : Array
      {
         return this._commendEquipment;
      }
      
      public function set commendEquipment(param1:Array) : void
      {
         this._commendEquipment = param1;
      }
   }
}

