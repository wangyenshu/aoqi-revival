// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import flash.display.Sprite;
   import mmo.interfaces.movestate.MoveStateType;
   
   public class SkinInfo
   {
      
      private var _actionInfo:Array;
      
      private var _moveStateLines:Object = null;
      
      public function SkinInfo()
      {
         super();
         this._actionInfo = this.getActionInfo();
      }
      
      public function get actionInfo() : Array
      {
         return this._actionInfo;
      }
      
      public function getLinesByMoveState(param1:String) : Vector.<int>
      {
         return this._moveStateLines[param1];
      }
      
      public function hasSpecialAction() : Boolean
      {
         return false;
      }
      
      public function action(param1:Sprite, param2:String) : Object
      {
         return null;
      }
      
      public function get haveStandMovie() : Boolean
      {
         return false;
      }
      
      protected function getActionInfo() : Array
      {
         return [ActionInfo.getInstance("ddzn",0,1,0),ActionInfo.getInstance("uuzn",1,1,0),ActionInfo.getInstance("ldzn",0,1,0),ActionInfo.getInstance("rdzn",0,1,0,1),ActionInfo.getInstance("llzn",0,1,0),ActionInfo.getInstance("rrzn",0,1,0,1),ActionInfo.getInstance("luzn",1,1,0),ActionInfo.getInstance("ruzn",1,1,0,1),ActionInfo.getInstance("ddwn",2,6,2),ActionInfo.getInstance("uuwn",3,6,2),ActionInfo.getInstance("ldwn",2,6,2),ActionInfo.getInstance("rdwn",2,6,2,1),ActionInfo.getInstance("llwn",2,6,2),ActionInfo.getInstance("rrwn",2,6,2,1),ActionInfo.getInstance("luwn",3,6,2),ActionInfo.getInstance("ruwn",3,6,2,1),ActionInfo.getInstance("ddsn",4,5,6),ActionInfo.getInstance("uusn",5,5,6),ActionInfo.getInstance("ldsn",4,5,6),ActionInfo.getInstance("rdsn",4,5,6,1),ActionInfo.getInstance("lusn",5,5,6),ActionInfo.getInstance("rusn",5,5,6,1),ActionInfo.getInstance("ddzr",6,1,0),ActionInfo.getInstance("uuzr",7,1,0),ActionInfo.getInstance("ldzr",6,1,0),ActionInfo.getInstance("rdzr",6,1,0,1),ActionInfo.getInstance("llzr"
         ,6,1,0),ActionInfo.getInstance("rrzr",6,1,0,1),ActionInfo.getInstance("luzr",7,1,0),ActionInfo.getInstance("ruzr",7,1,0,1),ActionInfo.getInstance("ddwr",6,4,2),ActionInfo.getInstance("uuwr",7,4,2),ActionInfo.getInstance("ldwr",6,4,2),ActionInfo.getInstance("rdwr",6,4,2,1),ActionInfo.getInstance("llwr",6,4,2),ActionInfo.getInstance("rrwr",6,4,2,1),ActionInfo.getInstance("luwr",7,4,2),ActionInfo.getInstance("ruwr",7,4,2,1),ActionInfo.getInstance("ddsr",4,5,6),ActionInfo.getInstance("uusr",5,5,6),ActionInfo.getInstance("ldsr",4,5,6),ActionInfo.getInstance("rdsr",4,5,6,1),ActionInfo.getInstance("lusr",5,5,6),ActionInfo.getInstance("rusr",5,5,6,1),ActionInfo.getInstance("ddzf",8,4,3),ActionInfo.getInstance("uuzf",9,4,3),ActionInfo.getInstance("ldzf",8,4,3),ActionInfo.getInstance("rdzf",8,4,3,1),ActionInfo.getInstance("llzf",8,4,3),ActionInfo.getInstance("rrzf",8,4,3,1),ActionInfo.getInstance("luzf",9,4,3),ActionInfo.getInstance("ruzf",9,4,3,1),ActionInfo.getInstance("ddwf",8,4,3),ActionInfo.getInstance("uuwf"
         ,9,4,3),ActionInfo.getInstance("ldwf",8,4,3),ActionInfo.getInstance("rdwf",8,4,3,1),ActionInfo.getInstance("llwf",8,4,3),ActionInfo.getInstance("rrwf",8,4,3,1),ActionInfo.getInstance("luwf",9,4,3),ActionInfo.getInstance("ruwf",9,4,3,1),ActionInfo.getInstance("ddsf",4,5,6),ActionInfo.getInstance("uusf",5,5,6),ActionInfo.getInstance("ldsf",4,5,6),ActionInfo.getInstance("rdsf",4,5,6,1),ActionInfo.getInstance("lusf",5,5,6),ActionInfo.getInstance("rusf",5,5,6,1)];
      }
      
      public function parseActionsForMoveStateType() : *
      {
         var _loc2_:String = null;
         var _loc3_:ActionInfo = null;
         if(this._moveStateLines != null)
         {
            return;
         }
         this.initMoveStateLines();
         var _loc1_:Vector.<int> = null;
         for each(_loc3_ in this._actionInfo)
         {
            _loc2_ = ActionInfo.getMoveStateTypeByAction(_loc3_.action);
            _loc1_ = this._moveStateLines[_loc2_];
            _loc1_.push(_loc3_.row);
         }
      }
      
      private function initMoveStateLines() : void
      {
         this._moveStateLines = {};
         this._moveStateLines[MoveStateType.WALK] = new Vector.<int>();
         this._moveStateLines[MoveStateType.FLY] = new Vector.<int>();
         this._moveStateLines[MoveStateType.RIDE] = new Vector.<int>();
         this._moveStateLines[MoveStateType.NULL] = new Vector.<int>();
      }
   }
}

