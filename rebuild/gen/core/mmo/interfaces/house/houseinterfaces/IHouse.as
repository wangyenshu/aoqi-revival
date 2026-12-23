// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.house.houseinterfaces.mountpoint.MountPointInfo;
   
   public interface IHouse extends IDispose
   {
      
      function get houseRes() : Sprite;
      
      function get container() : Sprite;
      
      function get mountPoints() : Vector.<MountPointInfo>;
      
      function addMountPoint(param1:MountPointInfo) : void;
      
      function getMountPointByType(param1:int) : MountPointInfo;
      
      function removeMountPoint(param1:MountPointInfo) : Boolean;
      
      function getItemInitPoint(param1:int) : Point;
      
      function get defaultInitPoint() : Point;
      
      function mountable(param1:int) : Boolean;
      
      function replaceWall(param1:Sprite) : void;
      
      function replaceFloor(param1:Sprite) : void;
   }
}

