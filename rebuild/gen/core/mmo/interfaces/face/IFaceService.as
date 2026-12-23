// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.face
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IInitService;
   
   public interface IFaceService extends IInitService
   {
      
      function getFace(param1:int, param2:Function, param3:* = null) : DisplayObject;
      
      function getFaceIds() : Array;
   }
}

