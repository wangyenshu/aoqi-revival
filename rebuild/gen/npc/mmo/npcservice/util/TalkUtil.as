// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.util
{
   import mmo.npcservice.config.NpcConfigLoader;
   
   public class TalkUtil
   {
      
      public function TalkUtil()
      {
         super();
      }
      
      public static function getDefultTalk(param1:int) : XML
      {
         var _loc2_:Array = NpcConfigLoader.instance.defaultTalk[param1];
         if(_loc2_ == null)
         {
            return null;
         }
         var _loc3_:* = _loc2_.length;
         return _loc2_[int(_loc3_ * Math.random())];
      }
   }
}

