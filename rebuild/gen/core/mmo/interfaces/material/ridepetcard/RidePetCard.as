// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.ridepetcard
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class RidePetCard extends Material
   {
      
      private static const MAX_DEGREE:int = 4;
      
      private var _degree:int;
      
      private var _type:int;
      
      private var _minLevel:int;
      
      private var _maxLevel:int;
      
      private var _upgradeFormula:int;
      
      private var _expValue:int;
      
      private var _upgradeItemCards:String;
      
      private var _upgradePetCards:String;
      
      private var _isRare:String;
      
      private var _isFantastic:String;
      
      private var _isInRank:String;
      
      private var _isRidable:String;
      
      public function RidePetCard(param1:int, param2:String, param3:String, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int, param10:String, param11:String, param12:int, param13:String, param14:String, param15:String, param16:String)
      {
         super(param1,MaterialTypes.RIDE_PET_CARD,param2,0,0,false,param12,false,0,param3);
         this._degree = param4;
         this._type = param5;
         this._minLevel = param6;
         this._maxLevel = param7;
         this._upgradeFormula = param8;
         this._expValue = param9;
         this._upgradeItemCards = param10;
         this._upgradePetCards = param11;
         this._isRare = param13;
         this._isFantastic = param14;
         this._isInRank = param15;
         this._isRidable = param16;
      }
      
      public function get degree() : int
      {
         return this._degree;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get maxLevel() : int
      {
         return this._maxLevel;
      }
      
      public function get upgradeFormula() : int
      {
         return this._upgradeFormula;
      }
      
      public function get expValue() : int
      {
         return this._expValue;
      }
      
      public function get upgradeItemCards() : String
      {
         return this._upgradeItemCards;
      }
      
      public function get upgradePetCards() : String
      {
         return this._upgradePetCards;
      }
      
      public function get isRare() : Boolean
      {
         return this._isRare == "true";
      }
      
      public function get isFantastic() : Boolean
      {
         return this._isFantastic == "true";
      }
      
      public function isMaxDegree() : Boolean
      {
         return this._degree >= MAX_DEGREE;
      }
      
      public function get minLevel() : int
      {
         return this._minLevel;
      }
      
      public function get isInRank() : Boolean
      {
         return this._isInRank == "true";
      }
   }
}

