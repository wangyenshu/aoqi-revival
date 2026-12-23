// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dianfengperfect
{
   import com.adobe.utils.StringUtil;
   
   public class DianFengPerfectOtherInfo
   {
      
      private var _commendStargod:Array;
      
      private var _commendStudy:Array;
      
      private var _commendGuardStoneId:int;
      
      private var _commendEquipment:Array;
      
      private var _commendLegendStone:Array;
      
      public function DianFengPerfectOtherInfo(param1:Array, param2:Array, param3:String, param4:String, param5:String)
      {
         var _loc6_:String = null;
         super();
         this._commendEquipment = [];
         if(StringUtil.isNullOrEmpty(param4) == false)
         {
            this._commendEquipment = param4.split(",");
         }
         this._commendLegendStone = [];
         if(StringUtil.isNullOrEmpty(param5) == false)
         {
            this._commendLegendStone = param5.split(",");
         }
         this._commendStargod = [];
         var _loc7_:int = 0;
         while(_loc7_ < param1.length)
         {
            _loc6_ = param1[_loc7_];
            if(_loc6_ == "")
            {
               break;
            }
            this._commendStargod.push(parseInt(_loc6_));
            _loc7_++;
         }
         this._commendStudy = new Array();
         _loc7_ = 0;
         while(_loc7_ < param2.length)
         {
            _loc6_ = param2[_loc7_];
            if(_loc6_ == "")
            {
               break;
            }
            this._commendStudy.push(parseInt(_loc6_));
            _loc7_++;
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
      
      public function copy() : DianFengPerfectOtherInfo
      {
         var _loc1_:Array = this._commendStargod.concat();
         var _loc2_:Array = this._commendStudy.concat();
         return new DianFengPerfectOtherInfo(_loc1_,_loc2_,this._commendGuardStoneId.toString(),this._commendEquipment.join(","),this._commendLegendStone.join(","));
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
      
      public function get commendLegendStone() : Array
      {
         return this._commendLegendStone;
      }
      
      public function set commendLegendStone(param1:Array) : void
      {
         this._commendLegendStone = param1;
      }
   }
}

