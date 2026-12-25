// REBUILT: a button of the 2014 interface over its place in the picture (Hud2014): an invisible
// hit area; under the mouse the button's piece of the picture is shown lit (as the 2014 buttons
// lit up; the 2014 over state itself is lost), pressed it sinks a pixel.
package mmo.controlbar
{
   import flash.display.Bitmap;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;

   public class HudButton extends Sprite
   {
      private var lit:Bitmap;
      private var onClick:Function;
      private var tip:String;
      private var sx:Number;
      private var sy:Number;

      /** r: the button in picture coordinates; shape: "rect" or "ellipse". */
      public function HudButton(r:Rectangle, onClick:Function, tip:String = "", shape:String = "rect")
      {
         super();
         this.onClick = onClick;
         this.tip = tip;
         this.sx = r.x + Hud2014.PICTURE_TO_STAGE.x;
         this.sy = r.y + Hud2014.PICTURE_TO_STAGE.y;
         this.x = this.sx;
         this.y = this.sy;
         this.lit = new Bitmap(Hud2014.piece(r));
         this.lit.filters = [new ColorMatrixFilter([1.18, 0, 0, 0, 18, 0, 1.18, 0, 0, 18, 0, 0, 1.18, 0, 18, 0, 0, 0, 1, 0]),
            new GlowFilter(0xFFF6B0, 0.9, 6, 6, 2, 2)];
         this.lit.visible = false;
         addChild(this.lit);
         graphics.beginFill(0, 0);
         if(shape == "ellipse")
         {
            graphics.drawEllipse(0, 0, r.width, r.height);
         }
         else
         {
            graphics.drawRect(0, 0, r.width, r.height);
         }
         graphics.endFill();
         buttonMode = true;
         useHandCursor = true;
         mouseChildren = false;
         addEventListener(MouseEvent.ROLL_OVER, this.over);
         addEventListener(MouseEvent.ROLL_OUT, this.out);
         addEventListener(MouseEvent.MOUSE_DOWN, this.down);
         addEventListener(MouseEvent.MOUSE_UP, this.up);
         addEventListener(MouseEvent.CLICK, this.click);
      }

      /** Moves the button (for one inside a sprite that is not at the stage's origin). */
      public function shift(dx:Number, dy:Number) : HudButton
      {
         this.sx += dx;
         this.sy += dy;
         this.x = this.sx;
         this.y = this.sy;
         return this;
      }

      private function over(e:MouseEvent) : void
      {
         this.lit.visible = true;
         if(this.tip != "")
         {
            HudTip.show(this.tip, this);
         }
      }

      private function out(e:MouseEvent) : void
      {
         this.lit.visible = false;
         this.x = this.sx;
         this.y = this.sy;
         HudTip.hide();
      }

      private function down(e:MouseEvent) : void
      {
         this.x = this.sx + 1;
         this.y = this.sy + 1;
      }

      private function up(e:MouseEvent) : void
      {
         this.x = this.sx;
         this.y = this.sy;
      }

      private function click(e:MouseEvent) : void
      {
         HudTip.hide();
         if(this.onClick != null)
         {
            try
            {
               this.onClick();
            }
            catch(err:Error)
            {
               Calls.log("button " + this.tip + ": " + err.message);
            }
         }
      }
   }
}
