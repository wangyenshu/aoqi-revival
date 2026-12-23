// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable
{
   import mmo.interfaces.IDispose;
   
   public interface ITalkable extends IDispose
   {
      
      function say(param1:String, param2:Boolean = false) : void;
      
      function smile(param1:int) : void;
   }
}

