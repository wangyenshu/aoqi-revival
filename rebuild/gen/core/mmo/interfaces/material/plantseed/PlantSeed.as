// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the 2014 ConfigReader has no farm_double_produce_seeds (a later list of seeds that gave twice): none do; without this the class, and the farm's Plant, UserPlant and PlantSeedService that use it, were stubbed.
package mmo.interfaces.material.plantseed
{
   import com.adobe.utils.StringUtil;
   import mmo.common.TimeUtil;
   import mmo.config.ConfigReader;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class PlantSeed extends Material
   {
      
      private static var doubleSeed:Array;
      
      private var _plantId:int;
      
      private var _outputId:int;
      
      private var _farmLevel:int;
      
      private var _seasion:int;
      
      private var _needTime:int;
      
      private var _exp:int;
      
      private var _quantity:int;
      
      public function PlantSeed(param1:int, param2:int, param3:String, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int, param10:int, param11:String)
      {
         var _loc12_:Boolean = param10 > 0;
         super(param1,MaterialTypes.PLANT_SEED,param3,0,param10,false,999,_loc12_,99,param11);
         this._plantId = param2;
         this._outputId = param9;
         this._farmLevel = param4;
         this._seasion = param5;
         this._needTime = param6;
         this._exp = param7;
         this._quantity = param8;
      }
      
      public static function min2DHM(param1:Number) : String
      {
         var _loc2_:Object = TimeUtil.minute2DHMS(param1);
         return (_loc2_.day == 0 ? "" : _loc2_.day + "天") + (_loc2_.hour == 0 ? "" : _loc2_.hour + "小时") + (_loc2_.min == 0 ? "" : _loc2_.min + "分钟");
      }
      
      public function get seedId() : int
      {
         return this.id;
      }
      
      public function get plantId() : int
      {
         return this._plantId;
      }
      
      public function get outputId() : int
      {
         return this._outputId;
      }
      
      public function get farmLevel() : int
      {
         return this._farmLevel;
      }
      
      public function get growSeason() : int
      {
         return this._seasion;
      }
      
      public function get needTime() : int
      {
         return this._needTime;
      }
      
      public function get dayDesc() : String
      {
         return min2DHM(this._needTime);
      }
      
      public function get gainExp() : int
      {
         return this._exp;
      }
      
      public function get expectOutput() : int
      {
         if(doubleSeed == null)
         {
            doubleSeed = StringUtil.split2IntegerArray("farm_double_produce_seeds" in ConfigReader.instance ? ConfigReader.instance["farm_double_produce_seeds"] : "","#");
         }
         if(doubleSeed.indexOf(id) != -1)
         {
            return this._quantity * 2;
         }
         return this._quantity;
      }
   }
}

