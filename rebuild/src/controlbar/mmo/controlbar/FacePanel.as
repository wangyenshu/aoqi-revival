// REBUILT: the faces of the bar's 😉 button: the face service's faces (faceview/view1 … 8,
// files of January 2014); a click shows it over the player (SceneTalkService.smile, an [Emote]
// to the room). The 2014 face panel is lost; its look is the bar's (RECONSTRUCTED).
package mmo.controlbar
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.interfaces.face.IFaceService;
   import mmo.interfaces.scenetalk.ISceneTalkService;

   public class FacePanel extends HudPanel
   {
      private static const COLS:int = 4;
      private static const CELL:int = 40;

      public function FacePanel()
      {
         super(COLS * CELL + 16, 2 * CELL + 34, "表情");
         var self:FacePanel = this;
         Calls.svc(IFaceService, function(fs:IFaceService):void
         {
            var ids:Array = fs.getFaceIds();
            for(var i:int = 0; i < ids.length; i++)
            {
               self.addFace(fs, int(ids[i]), i);
            }
         }, "faces");
      }

      private function addFace(fs:IFaceService, id:int, i:int) : void
      {
         var cell:Sprite = new Sprite();
         cell.graphics.beginFill(0xFFFFFF, 0.01);
         cell.graphics.drawRoundRect(0, 0, CELL - 4, CELL - 4, 8, 8);
         cell.graphics.endFill();
         cell.x = 10 + (i % COLS) * CELL;
         cell.y = 26 + int(i / COLS) * CELL;
         cell.buttonMode = true;
         var face:DisplayObject = fs.getFace(id, function(fid:int, mc:*):void
         {
         });
         face.x = 1;
         face.y = 1;
         face.width = CELL - 6;
         face.height = CELL - 6;
         cell.addChild(face);
         cell.mouseChildren = false;
         cell.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            cell.graphics.clear();
            cell.graphics.beginFill(0xF4B93A, 0.5);
            cell.graphics.drawRoundRect(0, 0, CELL - 4, CELL - 4, 8, 8);
            cell.graphics.endFill();
         });
         cell.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            cell.graphics.clear();
            cell.graphics.beginFill(0xFFFFFF, 0.01);
            cell.graphics.drawRoundRect(0, 0, CELL - 4, CELL - 4, 8, 8);
            cell.graphics.endFill();
         });
         cell.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            Calls.svc(ISceneTalkService, function(st:ISceneTalkService):void
            {
               st.smile(id);
            }, "smile");
            hide();
         });
         addChild(cell);
      }
   }
}
