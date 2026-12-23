// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import flash.geom.Point;
   
   public class FormationGridType
   {
      
      public static const NORMAL:int = 0;
      
      public static const HENG_ER:int = 1;
      
      public static const SHU_ER:int = 2;
      
      private static const ExtPointConfig:Object = {
         0:[],
         1:[[0,1]],
         2:[[1,0]]
      };
      
      public function FormationGridType()
      {
         super();
      }
      
      public static function getExtPoint(param1:int) : Array
      {
         var _loc4_:Array = null;
         var _loc2_:Array = ExtPointConfig[param1];
         var _loc3_:Array = [];
         if(_loc2_ != null)
         {
            for each(_loc4_ in _loc2_)
            {
               _loc3_.push(new Point(_loc4_[0],_loc4_[1]));
            }
         }
         return _loc3_;
      }
      
      public static function getStandPosition(param1:int, param2:int) : int
      {
         switch(param1)
         {
            case NORMAL:
               return param2;
            case HENG_ER:
               return param2;
            case SHU_ER:
               return param2 + 1;
            default:
               return -1;
         }
      }
   }
}

