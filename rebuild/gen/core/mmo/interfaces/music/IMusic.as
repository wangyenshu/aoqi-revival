// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.music
{
   import flash.media.Sound;
   import mmo.interfaces.IInitService;
   
   public interface IMusic extends IInitService
   {
      
      function getMusicByName(param1:String) : Sound;
   }
}

