// REBUILT from the later baseservice/iconservice.swf (decompiled; the 2014 copy is lost), with the
// places of the 2014 HUD: a January 2014 game screenshot (image 98 of
// interactext/spshieldfrog/frogcollectchipgame_res.swf) shows the icon slots, four at the top left
// (x 5, 70, 135, 200) and three at the top right left of the quest book (x 693, 758, 824), 55 wide,
// 65 apart, from y 12.
package mmo.iconservice2014
{
   public class IconServiceConfig
   {
      
      public static const STAGE_GAP_WIDTH:Number = 5;
      
      public static const STAGE_GAP_HEIGHT:Number = 12;
      
      public static const ICON_GAP_WIDTH:Number = 10;
      
      public static const ICON_GAP_HEIGHT:Number = 5;
      
      public static const ICON_WIDTH:Number = 55;
      
      public static const ICON_HEIGHT:Number = 55;
      
      /** The right edge of the top-right row. Its first icon is the quest book (taskpanel, 68
       *  wide: controlbar SideIcons), at the book's place in the picture (884); the slots left of
       *  it come at 822, 757, 692 (the picture's 824, 758, 693). */
      public static const RIGHT_TOP_EDGE:Number = 955;
      
      public static const ICON_MARGIN_ROW:Number = 10;
      
      public function IconServiceConfig()
      {
         super();
      }
      
      public static function get ICON_SPACE() : Number
      {
         return ICON_HEIGHT + ICON_MARGIN_ROW;
      }
   }
}

