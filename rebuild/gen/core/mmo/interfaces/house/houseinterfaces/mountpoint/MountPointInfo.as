// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.mountpoint
{
   import flash.display.DisplayObject;
   import mmo.interfaces.house.houseinterfaces.item.HouseItemTypes;
   
   public class MountPointInfo
   {
      
      private static var mountPointMap:Object;
      
      private var _type:int;
      
      private var _mountPoint:DisplayObject;
      
      private var _parent:MountPointInfo;
      
      public function MountPointInfo(param1:int, param2:DisplayObject)
      {
         super();
         if(mountPointMap == null)
         {
            this.initMap();
         }
         this._type = param1;
         this._mountPoint = param2;
      }
      
      private function initMap() : void
      {
         mountPointMap = {};
         mountPointMap[HouseItemTypes.NON_LIMITED] = [MountPointTypes.LEFT_WALL,MountPointTypes.MID_WALL,MountPointTypes.FLOOR];
         mountPointMap[HouseItemTypes.WALL_ORNAMENT] = [MountPointTypes.LEFT_WALL,MountPointTypes.MID_WALL];
         mountPointMap[HouseItemTypes.FLOOR_ORNAMENT] = [MountPointTypes.FLOOR];
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get mountPoint() : DisplayObject
      {
         return this._mountPoint;
      }
      
      public function get parent() : MountPointInfo
      {
         return this._parent;
      }
      
      public function set parent(param1:MountPointInfo) : void
      {
         this._parent = param1;
      }
      
      public function canMount(param1:int) : Boolean
      {
         if(!mountPointMap.hasOwnProperty(param1))
         {
            return false;
         }
         var _loc2_:Array = mountPointMap[param1] as Array;
         if(_loc2_.indexOf(this._type) != -1)
         {
            return true;
         }
         return false;
      }
   }
}

