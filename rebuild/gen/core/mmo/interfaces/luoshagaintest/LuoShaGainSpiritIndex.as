// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.luoshagaintest
{
   import mmo.loader.common.datastructures.HashMap;
   
   public class LuoShaGainSpiritIndex
   {
      
      public static const FLAME:int = 1;
      
      public static const FIVE_RING:int = 2;
      
      public static const SHIELD:int = 3;
      
      private static const idx2name:HashMap = new HashMap();
      
      idx2name.add(FLAME,"奥运火炬");
      idx2name.add(FIVE_RING,"奥运五环");
      idx2name.add(SHIELD,"奥运神盾");
      
      public function LuoShaGainSpiritIndex()
      {
         super();
      }
      
      public static function getSpiritNameByIndex(param1:int) : String
      {
         return idx2name.getValue(param1);
      }
   }
}

