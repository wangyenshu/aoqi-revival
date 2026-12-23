// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class BackgroundMovieHelper
   {
      
      private static var _instance:BackgroundMovieHelper;
      
      private var _scene:SceneBase;
      
      private var _isPlaying:Boolean;
      
      public function BackgroundMovieHelper()
      {
         super();
      }
      
      public static function get instance() : BackgroundMovieHelper
      {
         if(_instance == null)
         {
            _instance = new BackgroundMovieHelper();
         }
         return _instance;
      }
      
      public function playBackgroundMovie(param1:MovieClip, param2:Function = null) : void
      {
         var idx:int;
         var pt:Point;
         var movie:MovieClip = param1;
         var callback:Function = param2;
         if(SceneManager.getInstance().isLoading || this._isPlaying)
         {
            return;
         }
         this._scene = SceneManager.getInstance().loadedSceneInfo.scene;
         idx = int(LayerManager.getBaseScene().getChildIndex(this._scene.backGround));
         pt = LayerManager.getBaseScene().globalToLocal(new Point(0,0));
         movie.x = pt.x;
         movie.y = pt.y;
         LayerManager.getBaseScene().addChildAt(movie,idx + 1);
         movie.addFrameScript(movie.totalFrames - 1,function():void
         {
            DisplayUtil.stopAndRemove(movie);
            if(callback != null)
            {
               callback.apply();
            }
            _isPlaying = false;
         });
         movie.gotoAndPlay(1);
         this._isPlaying = true;
      }
   }
}

