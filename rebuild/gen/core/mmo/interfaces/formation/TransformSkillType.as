// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public class TransformSkillType
   {
      
      private static const LIST:Array = [];
      
      public static const ELEMENT_SKILL:TransformSkillType = _enum("元素技",["attribute"],false);
      
      public static const ENERGIZE_SKILL:TransformSkillType = _enum("赋能技",["buff"],false);
      
      public static const SELF_ELEMENT_SKILL:TransformSkillType = _enum("幻元技",["attribute"],true);
      
      private var _v:int;
      
      private var _desc:String;
      
      private var _effects:Array;
      
      private var _selfEffective:Boolean;
      
      public function TransformSkillType()
      {
         super();
      }
      
      private static function _enum(param1:String, param2:Array, param3:Boolean) : TransformSkillType
      {
         var _loc4_:TransformSkillType = new TransformSkillType();
         _loc4_._v = LIST.length;
         _loc4_._desc = param1;
         _loc4_._effects = param2;
         _loc4_._selfEffective = param3;
         LIST.push(_loc4_);
         return _loc4_;
      }
      
      public static function valueOf(param1:int) : TransformSkillType
      {
         var _loc2_:int = 0;
         while(_loc2_ < LIST.length)
         {
            if(LIST[_loc2_]._v == param1)
            {
               return LIST[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get value() : int
      {
         return this._v;
      }
      
      public function get effectAttribute() : Boolean
      {
         return this._effects.indexOf("attribute") != -1;
      }
      
      public function get effectBuff() : Boolean
      {
         return this._effects.indexOf("buff") != -1;
      }
      
      public function get selfEffective() : Boolean
      {
         return this._selfEffective;
      }
   }
}

