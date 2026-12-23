// REBUILT: the 2014 place plate at the top of the screen (Hud2014.PLATE): the scene's name, set
// when a scene is drawn (as the live IconBar does, SceneManagerEvent.SCENE_RENDER and the
// scene's sceneDesc); its compass opens the world map. The picture's top row is hidden under a
// white box: its outline is drawn back (RECONSTRUCTED).
package mmo.controlbar
{
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.interfaces.map.IMapService;

   public class PlacePlate extends Sprite
   {
      private var text:TextField;

      public function PlacePlate()
      {
         super();
         this.mouseEnabled = false; // the pictures do not take clicks (a Sprite would over their whole box): only the buttons do, the rest goes to the scene
         addChild(Hud2014.part(Hud2014.PLATE));
         var ox:Number = Hud2014.PICTURE_TO_STAGE.x;
         var oy:Number = Hud2014.PICTURE_TO_STAGE.y;
         graphics.lineStyle(2, 0x4A2A08);
         graphics.moveTo(398 + ox, 10 + oy);
         graphics.lineTo(529 + ox, 10 + oy);
         this.text = new TextField();
         var f:TextFormat = new TextFormat("宋体", 13, 0x6B3A0A, true);
         f.align = TextFormatAlign.CENTER;
         this.text.defaultTextFormat = f;
         this.text.selectable = false;
         this.text.mouseEnabled = false;
         this.text.x = 402 + ox;
         this.text.y = 14 + oy;
         this.text.width = 118;
         this.text.height = 20;
         addChild(this.text);
         addChild(new HudButton(new Rectangle(528, 9, 31, 30), function():void
         {
            Calls.svc(IMapService, function(s:IMapService):void
            {
               s.show();
            }, "地图");
         }, "世界地图", "ellipse"));
         Hud2014.clickThrough(this);
      }

      public function set place(s:String) : void
      {
         this.text.text = s != null ? s : "";
      }
   }
}
