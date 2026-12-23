// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import com.adobe.utils.StringUtil;
   
   public class UserFarmInfo
   {
      
      private var _owner:String;
      
      private var _exp:int;
      
      private var _count:int;
      
      private var _lands:Array;
      
      private var _plantCount2LandId:Object;
      
      private var _wexp:int;
      
      private var _hasMusic:Boolean;
      
      private var _hasWish:Boolean;
      
      private var _wid:int;
      
      private var _wclick:int;
      
      public function UserFarmInfo(param1:String)
      {
         super();
         this._owner = param1;
      }
      
      public function parseData(param1:Object) : void
      {
         this._exp = param1.exp;
         this._count = param1.lc;
         this._wexp = param1.me;
         this._hasMusic = param1.music;
         this._hasWish = param1.wt;
         this._wid = param1.w;
         this._wclick = param1.wc;
         var _loc2_:Array = StringUtil.split2IntegerArray(param1.l);
         this._lands = _loc2_;
         this._plantCount2LandId = {};
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            this._plantCount2LandId[_loc2_[_loc3_]] = 0;
            _loc3_++;
         }
      }
      
      public function updateExp(param1:int) : void
      {
         this._exp += param1;
      }
      
      public function expandFarmLand(param1:int) : void
      {
         if(this._lands.indexOf(param1) >= 0)
         {
            throw new Error("土地不能重复开垦，id:" + param1);
         }
         this._lands.push(param1);
         this._plantCount2LandId[param1] = 0;
      }
      
      public function addPlantCount(param1:int, param2:int = 1) : void
      {
         if(this._plantCount2LandId[param1] == null)
         {
            this._plantCount2LandId[param1] = param2;
         }
         else
         {
            this._plantCount2LandId[param1] += param2;
         }
      }
      
      public function get curExp() : int
      {
         return this._exp;
      }
      
      public function get level() : int
      {
         return FarmLevel.getLevelFromExp(this._exp);
      }
      
      public function get landCount() : int
      {
         return this._lands.length;
      }
      
      public function get userLands() : Array
      {
         return this._lands;
      }
      
      public function get owner() : String
      {
         return this._owner;
      }
      
      public function get levelInfo() : FarmLevel
      {
         return FarmLevel.getFarmLevelFromExp(this._exp);
      }
      
      public function getPlantCountByLandId(param1:int) : int
      {
         return this._plantCount2LandId[param1];
      }
      
      public function makeWish(param1:int) : void
      {
         this._hasWish = true;
         this._wid = param1;
         this._wclick = 0;
      }
      
      public function achieveWish() : void
      {
         this._wid = 0;
         this._wclick = 0;
      }
      
      public function clickWish() : void
      {
         ++this._wclick;
      }
      
      public function hearMusic() : Boolean
      {
         this._hasMusic = true;
         var _loc1_:WeatherLevel = this.weatherInfo;
         ++this._wexp;
         return this.weatherInfo.level > _loc1_.level;
      }
      
      public function get weatherExp() : int
      {
         return this._wexp;
      }
      
      public function get hasMusic() : Boolean
      {
         return this._hasMusic;
      }
      
      public function get hasWish() : Boolean
      {
         return this._hasWish;
      }
      
      public function get wishId() : int
      {
         return this._wid;
      }
      
      public function get wishClick() : int
      {
         return this._wclick;
      }
      
      public function get weatherInfo() : WeatherLevel
      {
         return WeatherLevel.getWeatherLevelFromExp(this._wexp);
      }
   }
}

