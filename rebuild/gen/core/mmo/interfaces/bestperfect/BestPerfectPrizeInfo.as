// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.bestperfect
{
   public class BestPerfectPrizeInfo
   {
      
      private var _fullLevel:int;
      
      private var _fullGenius:int;
      
      private var _fullStargod:int;
      
      private var _fullStudy:int;
      
      private var _allPerfect:int;
      
      private var _allPerfect4Vip:int;
      
      private var _fullGuardStone:int;
      
      private var _fullEquipment:int;
      
      private var _fullProficient:int;
      
      private var _fullLegendStone:int;
      
      private var _fullBadge:int;
      
      public function BestPerfectPrizeInfo(param1:int, param2:int, param3:int, param4:int, param5:String, param6:int, param7:int, param8:int, param9:int, param10:int)
      {
         super();
         var _loc11_:Array = param5.split(":");
         this._fullLevel = param1;
         this._fullGenius = param2;
         this._fullStargod = param3;
         this._fullStudy = param4;
         this._allPerfect = _loc11_[0];
         this._allPerfect4Vip = _loc11_[1] == null ? -1 : int(_loc11_[1]);
         this._fullGuardStone = param6;
         this._fullEquipment = param7;
         this._fullProficient = param8;
         this._fullLegendStone = param9;
         this._fullBadge = param10;
      }
      
      public function get fullBadge() : int
      {
         return this._fullBadge;
      }
      
      public function set fullLevel(param1:int) : void
      {
         this._fullLevel = param1;
      }
      
      public function get fullLevel() : int
      {
         return this._fullLevel;
      }
      
      public function set fullGenius(param1:int) : void
      {
         this._fullGenius = param1;
      }
      
      public function get fullGenius() : int
      {
         return this._fullGenius;
      }
      
      public function set fullStargod(param1:int) : void
      {
         this._fullStargod = param1;
      }
      
      public function get fullStargod() : int
      {
         return this._fullStargod;
      }
      
      public function set fullStudy(param1:int) : void
      {
         this._fullStudy = param1;
      }
      
      public function get fullStudy() : int
      {
         return this._fullStudy;
      }
      
      public function set allPerfect(param1:int) : void
      {
         this._allPerfect = param1;
      }
      
      public function get allPerfect() : int
      {
         return this._allPerfect;
      }
      
      public function set fullGuardStone(param1:int) : void
      {
         this._fullGuardStone = param1;
      }
      
      public function get fullGuardStone() : int
      {
         return this._fullGuardStone;
      }
      
      public function get allPerfect4Vip() : int
      {
         return this._allPerfect4Vip;
      }
      
      public function set allPerfect4Vip(param1:int) : void
      {
         this._allPerfect4Vip = param1;
      }
      
      public function get fullEquipment() : int
      {
         return this._fullEquipment;
      }
      
      public function set fullEquipment(param1:int) : void
      {
         this._fullEquipment = param1;
      }
      
      public function get fullProficient() : int
      {
         return this._fullProficient;
      }
      
      public function set fullProficient(param1:int) : void
      {
         this._fullProficient = param1;
      }
      
      public function get fullLegendStone() : int
      {
         return this._fullLegendStone;
      }
      
      public function set fullLegendStone(param1:int) : void
      {
         this._fullLegendStone = param1;
      }
      
      public function set fullBadge(param1:int) : void
      {
         this._fullBadge = param1;
      }
      
      public function copy() : BestPerfectPrizeInfo
      {
         return new BestPerfectPrizeInfo(this._fullLevel,this._fullGenius,this._fullStargod,this._fullStudy,"" + this._allPerfect + ":" + this._allPerfect4Vip,this._fullGuardStone,this._fullEquipment,this._fullProficient,this._fullLegendStone,this._fullBadge);
      }
   }
}

