// App settings
// GOOD: the key comes from an environment variable, not from the code.
module.exports = {
  region: "ca-central-1",
  awsAccessKeyId: process.env.AWS_ACCESS_KEY_ID,
};
