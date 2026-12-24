// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.data
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   
   public class ChoiceType
   {
      
      public static const type1:int = 1;
      
      public static const type2:int = 2;
      
      public static const type3:int = 3;
      
      public static const type4:int = 4;
      
      public static const type5:int = 5;
      
      public static const type6:int = 6;
      
      public static const type7:int = 7;
      
      public function ChoiceType()
      {
         super();
      }
      
      public static function getTypeSprite(param1:int) : Sprite
      {
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("mmo.npc.talk.MenuIcon" + param1) as Class;
         return new _loc2_() as Sprite;
      }
   }
}

