// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familybless
{
   public class FamilyBlessDefine
   {
      
      public var blessId:int;
      
      public var level2effect:Object;
      
      public var familyLevelLimit:int;
      
      public var level2exp:Object;
      
      public var name:String;
      
      public var maxLevel:int;
      
      public function FamilyBlessDefine(param1:int, param2:String, param3:Object, param4:int, param5:Object, param6:int)
      {
         super();
         this.blessId = param1;
         this.name = param2;
         this.level2effect = param3;
         this.familyLevelLimit = param4;
         this.level2exp = param5;
         this.maxLevel = param6;
      }
   }
}

