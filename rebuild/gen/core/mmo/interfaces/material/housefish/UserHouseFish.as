// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.housefish
{
   import mmo.common.TimeUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   
   public class UserHouseFish extends UserMaterial
   {
      
      private var _userFishId:int;
      
      private var _curOutput:int;
      
      private var _curState:int;
      
      private var _growTime:int;
      
      public function UserHouseFish(param1:Material)
      {
         super(param1,MaterialTypes.HOUSE_FISH,1,1);
      }
      
      public static function parse(param1:Object) : UserHouseFish
      {
         var _loc2_:int = int(param1.fi);
         var _loc3_:IHouseFishService = ServiceContainer.getService(IHouseFishService);
         var _loc4_:Material = _loc3_.getMaterialById(_loc2_);
         var _loc5_:UserHouseFish = new UserHouseFish(_loc4_);
         _loc5_.parseData(param1);
         return _loc5_;
      }
      
      public function parseData(param1:Object) : void
      {
         this._userFishId = param1.gfi;
         this._curOutput = param1.rbfc;
         this._curState = param1.s;
         this._growTime = param1.gs;
      }
      
      public function get userFishId() : int
      {
         return this._userFishId;
      }
      
      public function get fishId() : int
      {
         return this.materialId;
      }
      
      public function get currentOutput() : int
      {
         return this._curOutput;
      }
      
      public function get currentState() : int
      {
         return this._curState;
      }
      
      public function get growTime() : int
      {
         return this._growTime;
      }
      
      public function get needDayDesc() : String
      {
         var _loc1_:Object = TimeUtil.second2DHMS(HouseFish(this.material).needTime - this._growTime);
         if(_loc1_.second > 0)
         {
            ++_loc1_.min;
         }
         return (_loc1_.day == 0 ? "" : _loc1_.day + "天") + (_loc1_.hour == 0 ? "" : _loc1_.hour + "小时") + (_loc1_.min == 0 ? "" : _loc1_.min + "分钟");
      }
      
      public function get growRate() : int
      {
         return this._growTime / HouseFish(this.material).needTime * 100;
      }
      
      public function get growPhase() : int
      {
         if(this._curState == FishStates.Growup)
         {
            return FishGrowPhase.GROW_UP;
         }
         var _loc1_:Number = this.growRate;
         if(_loc1_ > 40)
         {
            return FishGrowPhase.GROWING;
         }
         if(_loc1_ > 20)
         {
            return FishGrowPhase.SMALL;
         }
         return FishGrowPhase.FRY;
      }
      
      public function get growPhaseDesc() : String
      {
         var _loc1_:int = this.growPhase;
         return FishGrowPhase.GROW_DESC[_loc1_];
      }
   }
}

