;;; -*- lexical-binding: t -*-
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("dd4582661a1c6b865a33b89312c97a13a3885dc95992e2e5fc57456b4c545176"
     "21d2bf8d4d1df4859ff94422b5e41f6f2eeff14dd12f01428fa3cb4cb50ea0fb"
     "f64189544da6f16bab285747d04a92bd57c7e7813d8c24c30f382f087d460a33"
     "0325a6b5eea7e5febae709dab35ec8648908af12cf2d2b569bedc8da0a3a81c1"
     "fffef514346b2a43900e1c7ea2bc7d84cbdd4aa66c1b51946aade4b8d343b55a"
     "088cd6f894494ac3d4ff67b794467c2aa1e3713453805b93a8bcb2d72a0d1b53"
     "ff24d14f5f7d355f47d53fd016565ed128bf3af30eb7ce8cae307ee4fe7f3fd0"
     "4990532659bb6a285fee01ede3dfa1b1bdf302c5c3c8de9fad9b6bc63a9252f7"
     "dfb1c8b5bfa040b042b4ef660d0aab48ef2e89ee719a1f24a4629a0c5ed769e8"
     "7ec8fd456c0c117c99e3a3b16aaf09ed3fb91879f6601b1ea0eeaee9c6def5d9"
     "3061706fa92759264751c64950df09b285e3a2d3a9db771e99bcbb2f9b470037"
     "4594d6b9753691142f02e67b8eb0fda7d12f6cc9f1299a49b819312d6addad1d"
     "19d62171e83f2d4d6f7c31fc0a6f437e8cec4543234f0548bad5d49be8e344cd"
     "aec7b55f2a13307a55517fdf08438863d694550565dee23181d2ebd973ebd6b8"
     "d481904809c509641a1a1f1b1eb80b94c58c210145effc2631c1a7f2e4a2fdf4" default))
 '(org-agenda-files
   '("~/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/status.org"
     "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/templates.org"
     "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/RisIntegration.org"
     "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/Muse.org"
     "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/misc.org"
     "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/Comments.org"
     "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/CMT.org"))
 '(org-ql-views
   '(("test" :buffers-files
      ("c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/misc.org"
       "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/Comments.org"
       "c:/Users/K160722/Documents/repos/Notes/Notes-Protected/Ticket Info & Notes/IReport/CMT.org")
      :query (rifle "todo") :sort (date) :narrow nil :super-groups
      ((:auto-todo)) :title "test")
     ("Overview: Agenda-like" :buffers-files org-agenda-files :query
      (and (not (done))
           (or (habit) (deadline auto) (scheduled :to today)
               (ts-active :on today)))
      :sort (todo priority date) :super-groups org-super-agenda-groups :title
      "Agenda-like")
     ("Overview: NEXT tasks" :buffers-files org-agenda-files :query
      (todo "NEXT") :sort (date priority) :super-groups org-super-agenda-groups
      :title "Overview: NEXT tasks")
     ("Calendar: Today" :buffers-files org-agenda-files :query
      (ts-active :on today) :title "Today" :super-groups org-super-agenda-groups
      :sort (priority))
     ("Calendar: This week"
      . #[0
          "\301 \302\303\304\305\304\306\304\307\310\301 \311\1!\10>\204\34\0\312\313\314\3D\"\210\211\315H\204\232\0\211\315\316\317\320\311\6\6!\10>\2048\0\312\313\314\6\10D\"\210\5\321H\204\223\0\5\321\311\6\10!\10>\210\6\7\322H\6\10\323H\6\11\324H\6\12\325H\6\13\326H\6\14\327H\5\203\215\0\4\203\215\0\3\203\215\0\2\203\215\0\1\203\215\0\211\203\215\0\330\331\6\7\6\7\6\7\6\7\6\7\6\7&\6!\266\206\202\221\0\330 \266\206I\210\5\321H\"!I\210\211\315H\262\1[\6\12#&\7\302\303\332\305\333\306\333\307\310\327\301 \311\1!\10>\204\300\0\312\313\314\3D\"\210\211\315H\204>\1\211\315\316\317\320\311\6\6!\10>\204\334\0\312\313\314\6\10D\"\210\5\321H\2047\1\5\321\311\6\10!\10>\210\6\7\322H\6\10\323H\6\11\324H\6\12\325H\6\13\326H\6\14\327H\5\2031\1\4\2031\1\3\2031\1\2\2031\1\1\2031\1\211\2031\1\330\331\6\7\6\7\6\7\6\7\6\7\6\7&\6!\266\206\2025\1\330 \266\206I\210\5\321H\"!I\210\211\315H\262\1Z\6\13#&\7\334\335 \336\337\5\340\6\6\257\5\341\342\343\344\345\346&\10\207"
          [cl-struct-ts-tags ts-now ts-apply :hour 0 :minute :second ts-adjust
                             day type-of signal wrong-type-argument ts 7
                             string-to-number format-time-string "%w" 17 3 2 1 4
                             5 6 float-time encode-time 23 59 org-ql-search
                             org-agenda-files ts-active :from :to :title
                             "This week" :super-groups org-super-agenda-groups
                             :sort (priority)]
          34
          ("c:/Users/K160722/.emacs.d/.local/straight/build-30.2/org-ql/org-ql-view.elc"
           . 2837)
          nil])
     ("Calendar: Next week"
      . #[0
          "\301\302\303\304 #\305\306\307\310\307\311\307\301\302\304 \312\1!\10>\204 \0\313\314\315\3D\"\210\211\303H\204\236\0\211\303\316\317\320\312\6\6!\10>\204<\0\313\314\315\6\10D\"\210\5\321H\204\227\0\5\321\312\6\10!\10>\210\6\7\322H\6\10\323H\6\11\324H\6\12\325H\6\13\326H\6\14\327H\5\203\221\0\4\203\221\0\3\203\221\0\2\203\221\0\1\203\221\0\211\203\221\0\330\331\6\7\6\7\6\7\6\7\6\7\6\7&\6!\266\206\202\225\0\330 \266\206I\210\5\321H\"!I\210\211\303H\262\1[\6\12#&\7\305\306\332\310\333\311\333\301\302\327\304 \312\1!\10>\204\304\0\313\314\315\3D\"\210\211\303H\204B\1\211\303\316\317\320\312\6\6!\10>\204\340\0\313\314\315\6\10D\"\210\5\321H\204;\1\5\321\312\6\10!\10>\210\6\7\322H\6\10\323H\6\11\324H\6\12\325H\6\13\326H\6\14\327H\5\2035\1\4\2035\1\3\2035\1\2\2035\1\1\2035\1\211\2035\1\330\331\6\7\6\7\6\7\6\7\6\7\6\7&\6!\266\206\2029\1\330 \266\206I\210\5\321H\"!I\210\211\303H\262\1Z\6\13#&\7\334\335 \336\337\5\340\6\6\257\5\341\342\343\344\345\346&\10\207"
          [cl-struct-ts-tags ts-adjust day 7 ts-now ts-apply :hour 0 :minute
                             :second type-of signal wrong-type-argument ts
                             string-to-number format-time-string "%w" 17 3 2 1 4
                             5 6 float-time encode-time 23 59 org-ql-search
                             org-agenda-files ts-active :from :to :title
                             "Next week" :super-groups org-super-agenda-groups
                             :sort (priority)]
          34
          ("c:/Users/K160722/.emacs.d/.local/straight/build-30.2/org-ql/org-ql-view.elc"
           . 2905)
          nil])
     ("Review: Recently timestamped" . org-ql-view-recent-items)
     (#("Review: Dangling tasks" 0 22 (help-echo "Tasks whose ancestor is done"))
      :buffers-files org-agenda-files :query (and (todo) (ancestors (done)))
      :title
      #("Review: Dangling tasks" 0 22 (help-echo "Tasks whose ancestor is done"))
      :sort (todo priority date) :super-groups ((:auto-parent t)))
     (#("Review: Stale tasks" 0 19
        (help-echo "Tasks without a timestamp in the past 2 weeks"))
      :buffers-files org-agenda-files :query (and (todo) (not (ts :from -14)))
      :title
      #("Review: Stale tasks" 0 19
        (help-echo "Tasks without a timestamp in the past 2 weeks"))
      :sort (todo priority date) :super-groups ((:auto-parent t)))
     (#("Review: Stuck projects" 0 22
        (help-echo "Tasks with sub-tasks but no NEXT sub-tasks"))
      :buffers-files org-agenda-files :query
      (and (todo) (descendants (todo)) (not (descendants (todo "NEXT")))) :title
      #("Review: Stuck projects" 0 22
        (help-echo "Tasks with sub-tasks but no NEXT sub-tasks"))
      :sort (date priority) :super-groups org-super-agenda-groups))))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )


(add-hook 'before-save-hook #'org-update-all-dblocks)
