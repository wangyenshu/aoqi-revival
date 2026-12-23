// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.barrage
{
   import flash.display.DisplayObject;
   
   public interface IBarrageCreater
   {
      
      function create(param1:String, param2:Object = null) : DisplayObject;
      
      function getBarrageHeight() : Number;
      
      function recycle(param1:DisplayObject) : void;
   }
}

