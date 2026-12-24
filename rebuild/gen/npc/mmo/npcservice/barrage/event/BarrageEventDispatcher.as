// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.barrage.event
{
   import flash.events.EventDispatcher;
   
   public class BarrageEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:BarrageEventDispatcher;
      
      public function BarrageEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : BarrageEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new BarrageEventDispatcher();
         }
         return _instance;
      }
      
      public function dispose() : void
      {
         _instance = null;
      }
   }
}

