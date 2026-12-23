// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.IDispose;
   
   public interface IPetCV extends IDispose
   {
      
      function get count() : int;
      
      function play(param1:int = 0, param2:Boolean = true, param3:Function = null) : void;
      
      function stop() : void;
      
      function isBGM() : Boolean;
   }
}

