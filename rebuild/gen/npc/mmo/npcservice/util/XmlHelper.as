// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.util
{
   public class XmlHelper
   {
      
      public function XmlHelper()
      {
         super();
      }
      
      public static function checkTaskXml(param1:XML, param2:String) : Boolean
      {
         var _loc4_:XML = null;
         var _loc3_:XMLList = param1.dialog;
         var _loc5_:int = 0;
         var _loc6_:* = _loc3_;
         for each(_loc4_ in _loc6_)
         {
            return checkHasProperty(_loc4_,param2);
         }
         return false;
      }
      
      private static function checkXml(param1:XML, param2:String) : Boolean
      {
         var _loc4_:String = null;
         var _loc3_:Array = ["@taskKey","@talk","@movie","@comic","@taskTips","@action"];
         _loc3_.push(param2);
         for each(_loc4_ in _loc3_)
         {
            if(param1.hasOwnProperty(_loc4_))
            {
               return true;
            }
         }
         return false;
      }
      
      private static function checkHasProperty(param1:XML, param2:String) : Boolean
      {
         var _loc5_:XML = null;
         var _loc6_:XMLList = null;
         var _loc7_:XMLList = null;
         var _loc8_:XML = null;
         var _loc9_:XML = null;
         var _loc3_:XMLList = param1.context;
         var _loc4_:Boolean = false;
         if(_loc3_ == null || _loc3_.length() <= 0)
         {
            _loc4_ = false;
         }
         for each(_loc5_ in _loc3_)
         {
            if(checkXml(_loc5_,param2))
            {
               return true;
            }
            _loc6_ = _loc5_.context;
            if(_loc6_ != null && _loc6_.length() > 0)
            {
               var _loc12_:int = 0;
               var _loc13_:* = _loc6_;
               for each(_loc9_ in _loc13_)
               {
                  return checkHasProperty(_loc5_,param2);
               }
            }
            _loc7_ = _loc5_.choice;
            if(_loc7_ == null || _loc7_.length() <= 0)
            {
               _loc4_ = false;
            }
            for each(_loc8_ in _loc7_)
            {
               if(checkXml(_loc8_,param2))
               {
                  return true;
               }
               _loc4_ = checkHasProperty(_loc8_,param2);
               if(_loc4_)
               {
                  return true;
               }
            }
         }
         return _loc4_;
      }
   }
}

