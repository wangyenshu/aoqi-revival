// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.core.brick
{
   import mmo.common.aoqi.packer.ISetResPacker;
   
   public interface IAQPanelBrick
   {
      
      function setPacker(param1:ISetResPacker) : void;
      
      function initClickMap(param1:Object) : void;
      
      function doInit() : void;
      
      function doUpdate() : void;
   }
}

