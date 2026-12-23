// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.dressily.action
{
   import mmo.play.player.dressily.mstate.IMovingState;
   import mmo.play.player.movable.Directions;
   
   public class ActionCodeHelper
   {
      
      public static const DDZN:String = "ddzn";
      
      public static const LDDN:String = "lddn";
      
      public function ActionCodeHelper()
      {
         super();
      }
      
      public static function getStandActionFromCoord(param1:Number, param2:Number, param3:IMovingState) : String
      {
         var _loc4_:String = getDirectionFromCoord(param1,param2);
         _loc4_ += "z";
         return param3.decorateAction(_loc4_);
      }
      
      public static function getMoveActionFromCoord(param1:Number, param2:Number, param3:IMovingState) : String
      {
         var _loc4_:String = getDirectionFromCoord(param1,param2);
         _loc4_ += "w";
         return param3.decorateAction(_loc4_);
      }
      
      public static function getStandActionFromAction(param1:String, param2:IMovingState) : String
      {
         if(param1 == "dance")
         {
            return param1;
         }
         param1 = getDirectionFromAction(param1);
         param1 += "z";
         return param2.decorateAction(param1);
      }
      
      public static function getMoveActionFromAction(param1:String, param2:IMovingState) : String
      {
         param1 = getDirectionFromAction(param1);
         param1 += "w";
         return param2.decorateAction(param1);
      }
      
      public static function getDirectionFromAction(param1:String) : String
      {
         if(param1 != null && param1.length >= 2)
         {
            return param1.substr(0,2);
         }
         return "ld";
      }
      
      public static function getDirectionFromCoord(param1:Number, param2:Number) : String
      {
         if(param1 > 0)
         {
            return param2 > 0 ? "rd" : "ru";
         }
         return param2 > 0 ? "ld" : "lu";
      }
      
      public static function isStanding(param1:String) : Boolean
      {
         return param1.charAt(2) == "z";
      }
      
      public static function isMoving(param1:String) : Boolean
      {
         return param1.charAt(2) == "w";
      }
      
      public static function isSitting(param1:String) : Boolean
      {
         return param1.charAt(2) == "d";
      }
      
      public static function isBaseAction(param1:String) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         if(param1.length > 4)
         {
            return false;
         }
         var _loc2_:String = param1.substr(0,2);
         if(Directions.DirList.indexOf(_loc2_) == -1)
         {
            return false;
         }
         return true;
      }
   }
}

