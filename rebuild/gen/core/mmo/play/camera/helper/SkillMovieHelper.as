// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class SkillMovieHelper
   {
      
      private static var _instance:SkillMovieHelper;
      
      private var _scene:SceneBase;
      
      private var _callback:Function;
      
      private var _movieEndSemephore:int = 0;
      
      private var _isPlaying:Boolean;
      
      public function SkillMovieHelper()
      {
         super();
      }
      
      public static function get instance() : SkillMovieHelper
      {
         if(_instance == null)
         {
            _instance = new SkillMovieHelper();
         }
         return _instance;
      }
      
      public function playSkillMovie(param1:MovieClip, param2:MovieClip, param3:MovieClip, param4:Function = null) : void
      {
         var bgIndex:int;
         var pt:Point;
         var rect:Rectangle;
         var frameMovie:MovieClip = param1;
         var characterMovie:MovieClip = param2;
         var wordMovie:MovieClip = param3;
         var callback:Function = param4;
         if(SceneManager.getInstance().isLoading || this._isPlaying)
         {
            return;
         }
         this._scene = SceneManager.getInstance().loadedSceneInfo.scene;
         this._callback = callback;
         bgIndex = int(LayerManager.getBaseScene().getChildIndex(this._scene.backGround));
         pt = LayerManager.getBaseScene().globalToLocal(new Point(0,0));
         rect = new Rectangle(0,0,LoaderContainer.stageWidth,LoaderContainer.stageHeight);
         frameMovie.x = pt.x;
         frameMovie.y = pt.y;
         frameMovie.scrollRect = rect;
         characterMovie.x = pt.x;
         characterMovie.y = pt.y;
         characterMovie.scrollRect = rect;
         wordMovie.x = pt.x;
         wordMovie.y = pt.y;
         wordMovie.scrollRect = rect;
         LayerManager.getBaseScene().addChildAt(frameMovie,bgIndex + 1);
         LayerManager.getBaseTop().addChild(characterMovie);
         LayerManager.getBaseTop().addChild(wordMovie);
         frameMovie.addFrameScript(frameMovie.totalFrames - 1,function():void
         {
            DisplayUtil.stopAndRemove(frameMovie);
            onMovieEnd();
         });
         characterMovie.addFrameScript(characterMovie.totalFrames - 1,function():void
         {
            DisplayUtil.stopAndRemove(characterMovie);
            onMovieEnd();
         });
         wordMovie.addFrameScript(wordMovie.totalFrames - 1,function():void
         {
            DisplayUtil.stopAndRemove(wordMovie);
            onMovieEnd();
         });
         frameMovie.gotoAndPlay(1);
         characterMovie.gotoAndPlay(1);
         wordMovie.gotoAndPlay(1);
         this._isPlaying = true;
      }
      
      private function onMovieEnd() : void
      {
         ++this._movieEndSemephore;
         if(this._movieEndSemephore == 3)
         {
            this._movieEndSemephore = 0;
            this._isPlaying = false;
            if(this._callback != null)
            {
               this._callback.apply();
            }
         }
      }
   }
}

