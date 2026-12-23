// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.housefish
{
   import mmo.common.TimeUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.fish.IFishService;
   
   public class HouseFish extends Material
   {
      
      private var _outputId:int;
      
      private var _expectOutput:int;
      
      private var _capacity:int;
      
      private var _needTime:int;
      
      public function HouseFish(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:String)
      {
         super(param1,MaterialTypes.HOUSE_FISH,param2,0,0,false,0,false,0,param7);
         this._outputId = param3;
         this._expectOutput = param4;
         this._capacity = param5;
         this._needTime = param6 * TimeUtil.SECOND_OF_HOUR;
      }
      
      public function get fishId() : int
      {
         return super.id;
      }
      
      public function get expectIncome() : int
      {
         var _loc1_:IFishService = ServiceContainer.getService(IFishService);
         return _loc1_.getFishById(this._outputId).sale * this._expectOutput;
      }
      
      public function get outputId() : int
      {
         return this._outputId;
      }
      
      public function get expectOutput() : int
      {
         return this._expectOutput;
      }
      
      public function get capacity() : int
      {
         return this._capacity;
      }
      
      public function get needTime() : int
      {
         return this._needTime;
      }
      
      public function get needDayDesc() : String
      {
         var _loc1_:Object = TimeUtil.second2DHMS(this._needTime);
         return (_loc1_.day == 0 ? "" : _loc1_.day + "天") + (_loc1_.hour == 0 ? "" : _loc1_.hour + "小时") + (_loc1_.min == 0 ? "" : _loc1_.min + "分钟");
      }
      
      private function compile() : void
      {
         var _loc1_:UserHouseFish = null;
         var _loc2_:FishManLevel = null;
      }
   }
}

