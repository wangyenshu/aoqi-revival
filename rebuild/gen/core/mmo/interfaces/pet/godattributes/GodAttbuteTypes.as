// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.godattributes
{
   public class GodAttbuteTypes
   {
      
      public static const Default:int = 0;
      
      public static const Light:int = 5;
      
      public static const Dark:int = 4;
      
      public static const Fire:int = 3;
      
      public static const Water:int = 2;
      
      public static const Grass:int = 1;
      
      public static const Gods:int = 6;
      
      public static const Giant:int = 7;
      
      public static const Fantasy:int = 8;
      
      private static const Type2Name_Map:Array = ["所有","神草","神水","神火","神暗","神光","神灵","巨人","神幻"];
      
      public function GodAttbuteTypes()
      {
         super();
      }
      
      public static function parseAttType2AttName(param1:int) : String
      {
         return Type2Name_Map[param1];
      }
      
      public static function parseJobName2AttType(param1:String) : int
      {
         return Type2Name_Map.indexOf(param1);
      }
      
      public static function parseAttName2AttType(param1:String) : int
      {
         return Type2Name_Map.indexOf(param1);
      }
   }
}

