// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.handler
{
   public class TaskTalkCombiner
   {
      
      public function TaskTalkCombiner()
      {
         super();
      }
      
      public static function combineTaskTalk(param1:XML, param2:Object, param3:Object) : void
      {
         var _loc4_:XMLList = param1.starter.s;
         setTaskTalkObj(_loc4_,param3);
         var _loc5_:XMLList = param1.talk.s;
         setTaskTalkObj(_loc5_,param2);
      }
      
      private static function setTaskTalkObj(param1:XMLList, param2:Object) : void
      {
         var _loc3_:XML = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         for each(_loc3_ in param1)
         {
            _loc4_ = _loc3_.@key;
            _loc5_ = _loc4_.split("#");
            if(param2[parseInt(_loc5_[0])] == null)
            {
               _loc7_ = {};
               param2[parseInt(_loc5_[0])] = _loc7_;
            }
            _loc6_ = param2[parseInt(_loc5_[0])];
            _loc6_[_loc4_] = _loc3_;
         }
      }
   }
}

