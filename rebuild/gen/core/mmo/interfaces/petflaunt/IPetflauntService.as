// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petflaunt
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IPetflauntService extends IInitService
   {
      
      function showDefaultPanel(param1:int, param2:Function) : void;
      
      function showCustomPanel(param1:Sprite, param2:int, param3:Function, param4:int = -1) : void;
   }
}

