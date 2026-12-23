// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familybless
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IService;
   
   public interface IFamilyBlessService extends IService
   {
      
      function getMyFamilyBless(param1:Function) : void;
      
      function getFamilyBlessViewById(param1:int, param2:int, param3:int, param4:int, param5:Boolean = false) : DisplayObject;
      
      function show() : void;
   }
}

