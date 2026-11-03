
CREATE SECRET RAKSHIT_PIPELINE_DB.INTEGRATIONS.Rakshit_GITHUB_PAT_SECRET
    TYPE = PASSWORD
    USERNAME = 'rakshit-1-m'
    PASSWORD = '<add_upur_password or PAT>'
    COMMENT = 'GitHub authentication for Rakshit_pipeline repository';


CREATE API INTEGRATION IF NOT EXISTS RAKSHIT_PIPELINE_GIT_API
    API_PROVIDER = GIT_HTTPS_API
    API_ALLOWED_PREFIXES = (
        'https://github.com/rakshit-1-m/Rakshit_pipeline'
    )
    ALLOWED_AUTHENTICATION_SECRETS = (
        RAKSHIT_PIPELINE_DB.INTEGRATIONS.Rakshit_GITHUB_PAT_SECRET
    )
    ENABLED = TRUE
    COMMENT = 'GitHub API integration for Rakshit_pipeline private repository';

