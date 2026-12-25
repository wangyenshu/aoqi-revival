// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the scene scripts of 2014 (aoyixingge's 超级阵 …) make formations with the 2014 arguments (id, name, level, positions, attribute, the power it needs): the live class takes (id, name, positions, attribute, pet limit, summonee) and threw ("cannot convert 10 to Array"); both are taken, the 2014 level kept.
package mmo.interfaces.formation
{
   import mmo.region.Translator;
   
   public class FormationDefine
   {
      
      public var id:int;
      
      public var name:String;
      
      public var data:Array;
      
      private var _attribute:String;
      
      private var _normalPetLimit:int;
      
      private var _summoneeOccupied:Boolean;
      
      private var _level:int = 10;
      
      public function FormationDefine(param1:int, param2:String, param3:*, param4:* = null, param5:* = 0, param6:* = false)
      {
         super();
         this.id = param1;
         this.name = Translator.translate(param2);
         if(!(param3 is Array))
         {
            // the 2014 arguments: (id, name, level, positions, attribute, power needed)
            this._level = int(param3);
            this.data = param4 as Array;
            this._attribute = param5 is String ? String(param5) : "";
            this._normalPetLimit = this.data == null ? 0 : int(this.data.length);
            this._summoneeOccupied = false;
            return;
         }
         this.data = param3;
         this._attribute = param4;
         this._normalPetLimit = int(param5) == 0 ? int(this.data.length) : int(param5);
         this._summoneeOccupied = Boolean(param6);
      }
      
      public function get attribute() : String
      {
         return scaled(this._attribute, this.level);
      }

      /** RECONSTRUCTED: a formation's bonus grows with its level, the table's (level 10) value a tenth a level (格挡阵: 格挡率+2% at level 1 … +20% at level 10). */
      public static function scaled(text:String, level:int) : String
      {
         if(text == null || level >= 10 || level <= 0)
         {
            return text;
         }
         return text.replace(/(\d+(?:\.\d+)?)%/g, function(... m):String
         {
            var v:Number = Math.round(Number(m[1]) * level) / 10;
            return String(v) + "%";
         });
      }
      
      public function get advancedAttribute() : String
      {
         return this.attribute;
      }
      
      public function isOnFormation(param1:int) : Boolean
      {
         return !FormationPos.DISABLE_POS.match(this.data.indexOf(param1));
      }
      
      public function getPos(param1:int) : FormationPos
      {
         return this.isOnFormation(param1) ? FormationPos.ENABLE_POS : FormationPos.DISABLE_POS;
      }
      
      public function getEmptyPs() : String
      {
         var _loc1_:Array = [];
         var _loc2_:int = 0;
         while(_loc2_ < FormationImageConfig.FORMATION_IMAGE_NUM)
         {
            if(this.data.indexOf(_loc2_) < 0)
            {
               _loc1_.push(FormationPos.DISABLE_POS.pos);
            }
            else
            {
               _loc1_.push(FormationPos.ENABLE_POS.pos);
            }
            _loc2_++;
         }
         return _loc1_.join("#");
      }
      
      public function get normalPetLimit() : int
      {
         return this._normalPetLimit;
      }
      
      public function get summoneeOccupied() : Boolean
      {
         return this._summoneeOccupied;
      }
      
      /** The level of each formation the player has learned (Formation.create, and the panel's level-ups: play/BootLoader). */
      public static var playerLevels:Object = {};

      public function get level() : int
      {
         return playerLevels[this.id] != null ? int(playerLevels[this.id]) : this._level;
      }
      
      /** RECONSTRUCTED: 金币 for the next level, 1000 for each level the formation has (none at level 10). */
      public function get levelUpMoney() : int
      {
         return this.level < 10 ? 1000 * this.level : 0;
      }
      
      public function get upgradeMoney() : int
      {
         return 0;
      }
   }
}

